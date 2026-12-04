# NDCG

*AI Engineer › Statistics & Probability › Evaluation Metrics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/ndcg

MAP in the previous lesson treated every relevant document as equally useful. Real relevance often comes in grades: one article answers the question fully another helps a little and a third is off topic. This lesson covers NDCG (Normalized Discounted Cumulative Gain) which scores a ranking using these graded labels and compares it with the best possible ordering.

![Documents that are not just relevant or not but relevant in different degrees NDCG weighing a ranking by how well it matches those varying degrees of real relevance a nuanced ranking score that rewards getting the best match at the very top](../images/ndcg/1785957796052-96645084.png)

*This is what NDCG measures: how well a ranking matches varying graded degrees of relevance not just a binary relevant-or-not judgment.*

---

## 1. Introduction

### 1.1 What is it?

NDCG gives each result a gain equal to its relevance grade then shrinks that gain the lower the result sits in the list. Adding these discounted gains gives DCG. Dividing DCG by the DCG of the ideal ordering (IDCG) gives NDCG which always lies between 0 and 1 where 1 means the ranking is as good as it can be.

### 1.2 Why does it exist?

MAP covered in the previous lesson treats every relevant document as equally important. NDCG exists for tasks where relevance varies in degree some documents being much more useful than others.

### 1.3 Why should you learn it?

NDCG@10 is the main metric of the BEIR benchmark and of the retrieval tasks on the MTEB leaderboard that people use to compare embedding models. When you pick an embedding model for RAG later in the course this is the number you will read so it pays to know what it means.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A movie recommendation that ranks a perfectly matching film below a merely decent one wastes the real opportunity since not every relevant recommendation is equally good. NDCG measures a ranking system for that same nuanced difference in degree of relevance.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's search system scored well on MAP covered in the previous lesson treating every relevant result equally but users still complained the very best match often was not ranked first. Measuring NDCG revealed the ranking was not properly rewarding the highest-degree matches.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> MAP covered in the previous lesson treats every relevant document equally. NDCG is needed whenever relevance varies in degree rewarding a ranking that places the truly best match at the very top.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Graded relevance | A label with several levels such as 0 not relevant 1 partly relevant 2 relevant 3 perfect |
| Gain | The value a result contributes before discounting. Usually its grade or 2 to the power grade minus 1 |
| Discount | Division by log2(rank + 1) so lower positions count less |
| DCG@K | The sum of discounted gains over the top K results |
| IDCG@K | The DCG@K of the ideal ordering built from all labelled documents for the query |
| NDCG@K | DCG@K divided by IDCG@K |

### 3.2 Fundamental principles

MAP covered in the previous lesson treats every relevant document as equally important. NDCG weighs ranking quality by varying degrees of real graded relevance.

![MAP covered in the previous lesson treating every relevant document as equally important compared with NDCG weighing ranking quality by varying degrees of real graded relevance](../images/ndcg/1785957798511-511402219.png)

*This comparison shows why NDCG matters more than MAP whenever relevance is not simply binary.*

### 3.3 Important components

- Graded relevance scores capturing varying levels of usefulness not just relevant or not.
- Discounted cumulative gain rewarding a highly relevant document ranked near the top.
- The ideal ranking the best possible ordering used for normalization.

The formulas with linear gain are: DCG@K = sum over ranks i from 1 to K of rel_i / log2(i + 1) and NDCG@K = DCG@K / IDCG@K. Another common choice uses gain 2 to the power rel_i minus 1 which rewards the top grades even more. Here is a worked example where the system returns grades 3 0 2 1 and the ideal order is 3 2 1 0.

| Rank | Grade returned | Discount log2(rank + 1) | Discounted gain | Ideal grade | Ideal discounted gain |
|---|---|---|---|---|---|
| 1 | 3 | 1.000 | 3.000 | 3 | 3.000 |
| 2 | 0 | 1.585 | 0.000 | 2 | 1.262 |
| 3 | 2 | 2.000 | 1.000 | 1 | 0.500 |
| 4 | 1 | 2.322 | 0.431 | 0 | 0.000 |

DCG@4 = 4.431 and IDCG@4 = 4.762 so NDCG@4 = 4.431 / 4.762 = 0.930. The one zero grade at rank 2 costs about 7 percent.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Documents are each given a graded relevance score not just relevant or not.
> - A ranked list's actual order is compared against the ideal best possible order.
> - A discounted gain rewards highly relevant documents ranked near the top.
> - NDCG normalizes that gain against the ideal ranking to produce a clean comparable score.

### 4.2 Internal processing

Documents get graded relevance scores an actual ranking gets compared to the ideal one discounted gain rewards top-ranked relevant items and normalizing against the ideal gives NDCG.

![Documents each given a graded relevance score not just relevant or not a ranked list's actual order compared against the ideal best possible order a discounted gain rewarding highly relevant documents ranked near the top NDCG normalizing that gain against the ideal ranking to produce a clean comparable score](../images/ndcg/1785957800288-31506487.png)

*This flow is the practical process behind computing NDCG for graded relevance.*

### 4.3 Data flow

For each query you look up the grade of every result in the top K. You divide each grade by log2(rank + 1) and add them to get DCG@K. Separately you sort all the labelled grades for that query from highest to lowest and take the top K to build IDCG@K. NDCG@K is the ratio and the final number is the mean over queries. A key detail is that the ideal list must come from all labelled documents and not just the ones your system returned. Otherwise a system that misses the best document is never punished for it. The diagram below sums up why this number is worth tracking.

![Why NDCG matters when relevance varies in degree including rewarding placing the single best match at the very top not just any relevant document fitting tasks where some results are more useful than others and being a widely used standard metric in real search and recommendation systems](../images/ndcg/1785957802355-821849268.png)

*Recognizing these benefits together is why NDCG is the standard choice whenever relevance comes in varying degrees.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A search or recommendation system with documents at varying degrees of real relevance has the actual ranking compared against the ideal best possible ordering by relevance. A discounted cumulative gain rewards the most relevant documents ranked near the top and NDCG reveals how close the actual ranking comes to the ideal best possible one.

![A search or recommendation system with documents at varying degrees of real relevance the actual ranking compared against the ideal best possible ordering by relevance a discounted cumulative gain rewarding the most relevant documents ranked near the top NDCG revealing how close the actual ranking comes to the ideal best possible one](../images/ndcg/1785957804174-260652613.png)

*This end-to-end view is how NDCG measures how close a real ranking comes to the ideal best possible one.*

### 5.2 Component interaction

- The next lesson covers Hit Rate the simplest check of whether any relevant result appeared at all.
- This builds on MAP from the previous lesson and adds graded relevance and a smooth position discount.
- Logarithms from the Information Theory module explain why the discount shrinks quickly at the top and slowly further down.

### 5.3 Scalability considerations

NDCG requires graded relevance labels that take more effort to establish than simple binary relevance labels but it can still be computed automatically at scale once available.

### 5.4 Where it fits in production

NDCG fits search and recommendation systems where relevance comes in degrees like ranking products by how well they match a query not just whether they match at all.

---

## 6. Examples

### 6.1 Beginner example

Three results with grades 1 2 and 0. The ideal order would put the grade 2 result first.

```python
import math

grades = [1, 2, 0]

dcg = 0.0
for rank, rel in enumerate(grades, start=1):
    contribution = rel / math.log2(rank + 1)
    dcg += contribution
    print(f"rank {rank}: grade {rel} / log2({rank + 1}) = {contribution:.4f}")

ideal = sorted(grades, reverse=True)
idcg = sum(rel / math.log2(rank + 1) for rank, rel in enumerate(ideal, start=1))

print("DCG  =", round(dcg, 4))
print("IDCG =", round(idcg, 4))
print("NDCG =", round(dcg / idcg, 4))

# Output:
# rank 1: grade 1 / log2(2) = 1.0000
# rank 2: grade 2 / log2(3) = 1.2619
# rank 3: grade 0 / log2(4) = 0.0000
# DCG  = 2.2619
# IDCG = 2.6309
# NDCG = 0.8597
```

### 6.2 Intermediate example

Two rankers score the same five documents. scikit-learn's ndcg_score sorts by each ranker's scores and compares the result with the ideal order. It uses the linear gain shown in this lesson.

```python
import numpy as np
from sklearn.metrics import ndcg_score

true_relevance = np.array([[3, 2, 0, 1, 0]])
ranker_one_scores = np.array([[0.9, 0.8, 0.7, 0.2, 0.1]])
ranker_two_scores = np.array([[0.6, 0.9, 0.8, 0.3, 0.1]])

for name, scores in [("ranker one", ranker_one_scores), ("ranker two", ranker_two_scores)]:
    print(name, "NDCG@3 =", round(ndcg_score(true_relevance, scores, k=3), 4))

# Output:
# ranker one NDCG@3 = 0.895
# ranker two NDCG@3 = 0.735
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team choosing an embedding model for Hindi and English support articles builds a labelled set with grades 0 to 3 and measures NDCG@10 for three models. The model that ranks first on a public leaderboard comes second on their own data which is why they test on their own queries before switching.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete implementation of NDCG@K that builds the ideal list from all labelled documents for the query.

```python
import math


def dcg(gains):
    return sum(rel / math.log2(rank + 1) for rank, rel in enumerate(gains, start=1))


def ndcg_at_k(ranked_ids, relevance, k):
    actual = [relevance.get(doc, 0) for doc in ranked_ids[:k]]
    ideal = sorted(relevance.values(), reverse=True)[:k]
    ideal_dcg = dcg(ideal)
    return dcg(actual) / ideal_dcg if ideal_dcg > 0 else 0.0


if __name__ == "__main__":
    relevance = {"d1": 2, "d2": 0, "d3": 3, "d4": 1, "d5": 3}
    ranked_ids = ["d1", "d2", "d3", "d4"]
    print("NDCG@4:", round(ndcg_at_k(ranked_ids, relevance, k=4), 4))
    print("NDCG@4 if d5 is ignored:", round(ndcg_at_k(ranked_ids, {d: r for d, r in relevance.items() if d != "d5"}, k=4), 4))

# Output:
# NDCG@4: 0.6216
# NDCG@4 if d5 is ignored: 0.8254
```

### 7.2 Code explanation

- dcg divides each gain by log2(rank + 1) so rank 1 is divided by 1 and rank 3 by 2.
- ndcg_at_k looks up grades for the returned documents and gives unlabelled documents a grade of 0.
- The ideal list is built from every labelled grade so the grade 3 document d5 that the system missed lowers the score to 0.6216.
- The second print shows the common mistake of building the ideal list from the returned documents only which inflates the score to 0.8254.

### 7.3 Best coding practices

- Build IDCG from all labelled documents for the query and not only the returned ones.
- State the gain formula and the cut off such as NDCG@10 with linear gain.
- Use graded labels wherever relevance varies in degree rather than collapsing them to yes or no.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn has ndcg_score and dcg_score in sklearn.metrics using linear gain.
- ranx pytrec_eval and ir-measures compute NDCG from a run and qrels file. ranx also offers the exponential gain variant.
- TorchMetrics has a RetrievalNormalizedDCG metric in its retrieval module.

### 8.2 Frameworks

Learning to rank libraries such as XGBoost and LightGBM provide ndcg as an evaluation metric and train ranking models with LambdaRank style objectives that optimise it. The beir package and MTEB both report NDCG@10 for retrieval.

### 8.3 Tools

You need graded relevance labels. TREC collections often use 0 to 2 or 0 to 3 grades. Public sets such as MS MARCO have mostly binary labels so their NDCG behaves much like a position weighted precision.

### 8.4 When to use each

Use NDCG when relevance varies in degree or when you want one position aware number for a whole list. Use MAP from the previous lesson when labels are binary and Hit Rate from the next lesson for a quick yes or no sanity check.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Rewards placing the single best match at the very top not just any relevant document.
- Fits tasks where some results are more useful than others.

### 9.2 Drawbacks

- Graded labels take more effort and labellers often disagree on the middle grades.
- The gain formula and the log discount are design choices. Linear and exponential gains can rank two systems differently.
- Because it is normalised per query NDCG hides how many relevant documents a query has.

### 9.3 Trade-offs

NDCG trades some added labeling complexity for a more nuanced accurate measure of ranking quality.

### 9.4 Common mistakes

- Building the ideal ordering from the returned list instead of from all labels.
- Comparing NDCG scores computed with different gain formulas or grading scales.
- Forgetting the cut off so NDCG over a 1000 item list is compared with NDCG@10.

---

## 10. Best Practices

### 10.1 Industry standards

NDCG@10 is the most common headline metric in modern retrieval and embedding benchmarks and is widely used for search and recommendation ranking.

### 10.2 Optimization techniques

Invest in establishing a consistent well-defined graded relevance scale before relying on NDCG for real decisions.

### 10.3 Performance recommendations

Compute NDCG at a meaningful cutoff matching how many results a real user would see.

---

## 11. Real Company Usage

### 11.1 BEIR benchmark

The BEIR zero shot retrieval benchmark reports NDCG@10 as its main score across its datasets.

### 11.2 MTEB leaderboard

The Massive Text Embedding Benchmark uses NDCG@10 as the main score for its retrieval tasks and this is how most people compare embedding models today.

### 11.3 Recommender research

The Neural Collaborative Filtering paper by He and others in 2017 evaluated with HR@10 and NDCG@10 and many recommendation papers since follow the same protocol.

### 11.4 XGBoost and LightGBM

Both libraries offer NDCG as an evaluation metric for their ranking objectives and LightGBM uses it by default for lambdarank. This is how many search teams train and tune learning to rank models.

### 11.5 LETOR and Yahoo learning to rank

Microsoft's LETOR datasets and the Yahoo Learning to Rank Challenge used graded labels and reported NDCG which shaped how ranking models are compared.

### 11.6 Product search

E-commerce and travel search teams generally use NDCG with graded labels such as exact match substitute and irrelevant since a close substitute is still useful to a shopper.

### 11.7 Production architecture

A typical setup keeps a graded test set per product area runs NDCG@10 for every ranking or embedding change and reviews the queries with the biggest drops by hand.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build an NDCG evaluation for a small search or recommendation ranking system using a 0 to 3 grading scale.

### 12.2 Step-by-step implementation

1. Define a consistent graded relevance scale for your task like highly relevant somewhat relevant and not relevant.
2. Run your ranking system and record the graded relevance of each result in order.
3. Calculate NDCG for your ranking against the ideal ordering.
4. Describe how you would tune ranking to improve a low NDCG score.

### 12.3 Production-ready approach

A production-ready approach establishes a consistent graded relevance scale tracks NDCG continuously and tunes ranking to prioritize the best matches at the top.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a ranking algorithm treating all relevant results as equally good failing to prioritize higher-degree matches.

### 13.2 Debugging techniques

When NDCG is low check whether your ranking algorithm uses graded relevance signals or only a simplified binary one.

### 13.3 Monitoring

Monitor NDCG continuously in production especially after a ranking algorithm or relevance model change.

### 13.4 Logging

Log the graded relevance of every ranked result supporting later NDCG analysis.

### 13.5 Security

Ensure ranking logic does not inadvertently prioritize a sensitive or inappropriate result based on a flawed relevance signal.

### 13.6 Cost optimization

A higher NDCG means users find their best match faster improving overall product satisfaction and reducing repeated interactions.

---

## 14. Summary

### 14.1 Key takeaways

- NDCG scores a ranking using graded relevance and a log discount for lower positions.
- It divides by the ideal DCG built from all labelled documents so it lies between 0 and 1.
- It is the headline metric of BEIR and the MTEB retrieval tasks.

### 14.2 Important points to remember

- Use NDCG when relevance varies in degree not just binary relevant or not.
- Establish a consistent well-defined graded relevance scale before relying on it.
- The next lesson covers Hit Rate the simplest measure of whether any relevant result appeared at all.

### 14.3 Quick revision

NDCG weighs a ranking's quality by how well it matches varying graded degrees of relevance rewarding placing the single best match at the very top. The next lesson covers Hit Rate the simplest measure of whether any relevant result appeared at all.

