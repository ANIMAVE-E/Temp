# MAP

*AI Engineer › Statistics & Probability › Evaluation Metrics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/map

MRR in the previous lesson looked only at where the first relevant result appears. This lesson covers MAP (Mean Average Precision) which looks at the position of every relevant document. It rewards a ranking that puts all relevant documents near the top and not only the first one.

![A ranked list containing several relevant documents not just one MAP measuring ranking quality across every one of those relevant documents a fuller picture of ranking quality not just whether the first result was good](../images/map/1785957686762-447352507.png)

*This is what MAP measures: overall ranking quality across every relevant document in a list not just whether the very first one was good.*

---

## 1. Introduction

### 1.1 What is it?

For one query average precision (AP) is the average of the precision values measured at each rank where a relevant document appears. Relevant documents that never appear add 0. MAP is the mean of AP over all queries in the test set. It reuses the P@K calculation from two lessons ago at every relevant position.

### 1.2 Why does it exist?

MRR covered in the previous lesson only considers where the first relevant result appears. MAP exists to give a fuller picture considering the ranking of every relevant document a query has.

### 1.3 Why should you learn it?

MAP was the headline metric of TREC for many years and is still a standard number in information retrieval papers and recommendation competitions. Understanding AP also makes the mAP score used in computer vision object detection easy to read since both average precision across a ranked list.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A reading list with the best book ranked first but the second and third best books buried far down still gives a poor overall reading experience compared to one with all the good books ranked near the top. MAP measures a retrieval system for that same kind of full-list ranking quality.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's search feature scored well on MRR covered in the previous lesson since the first result was usually good but users still complained the rest of the list felt poorly ranked. Measuring MAP revealed that the ranking quality dropped off significantly after the first result.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> MRR from the previous lesson only checks the first relevant result. MAP is needed for any system that shows a list where the order of every relevant document matters.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Average precision (AP) | For one query the sum of P@k at every rank k holding a relevant document divided by R the total number of relevant documents |
| Mean average precision (MAP) | AP averaged over all test queries |
| MAP@K | A variant that only looks at the first K results |
| Full list ranking | Judging the placement of every relevant item and not only the first |

### 3.2 Fundamental principles

MRR covered in the previous lesson only considers where the first relevant result appears. MAP considers the ranking of every relevant document not just the first.

![MRR covered in the previous lesson only considering where the first relevant result appears compared with MAP considering the ranking of every relevant document not just the first](../images/map/1785957688926-576119567.png)

*This comparison shows why MAP gives a fuller picture than MRR for a system displaying multiple ranked results.*

### 3.3 Important components

- Per-position precision calculated at every point a relevant document appears.
- Average precision combining those per-position values into one per-query score.
- Mean average precision averaging that score across many test queries.

For one query: AP = (P@k1 + P@k2 + ... ) / R where k1 k2 and so on are the ranks that hold relevant documents and R is the total number of relevant documents. MAP = (AP of query 1 + ... + AP of query Q) / Q. Here is a worked example where R = 3 and the list holds two of them.

| Rank | Label | Hits so far | Precision at this rank | Counted in AP? |
|---|---|---|---|---|
| 1 | R | 1 | 1/1 = 1.00 | Yes |
| 2 | N | 1 | 1/2 = 0.50 | No |
| 3 | R | 2 | 2/3 = 0.67 | Yes |
| 4 | N | 2 | 2/4 = 0.50 | No |
| 5 | N | 2 | 2/5 = 0.40 | No |

AP = (1.00 + 0.67) / 3 = 0.56. The third relevant document was never retrieved so it adds 0 but still counts in the denominator.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - A ranked list contains several relevant documents.
> - Precision is calculated at every position where a relevant document appears.
> - Those per-position precision values are averaged into a single score per query.
> - MAP averages that score across many queries into one overall ranking metric.

### 4.2 Internal processing

A ranked list has several relevant documents precision gets calculated at each of their positions those values get averaged per query and averaging across queries gives MAP.

![A ranked list containing several relevant documents precision calculated at every position where a relevant document appears those per-position precision values averaged into a single score per query MAP averaging that score across many queries into one overall ranking metric](../images/map/1785957690595-402030292.png)

*This flow is the practical process behind computing MAP for full-list ranking quality.*

### 4.3 Data flow

For each query you walk down the ranked list. Every time you meet a relevant document you note the precision at that rank. You add these values and divide by R the total number of relevant documents for that query. Dividing by R and not by the number found means a missed relevant document costs you. You then average AP over all queries to get MAP. Some libraries and competitions use a MAP@K variant that divides by the smaller of R and K so always check which definition a number uses before comparing. The diagram below sums up why this number is worth tracking.

![Why MAP matters for a fuller ranking quality picture including rewarding ranking every relevant document high not just the first one fitting a system displaying multiple results not just a single top answer and being a widely used standard metric in real information retrieval systems](../images/map/1785957692227-746429955.png)

*Recognizing these benefits together is why MAP is the standard choice for evaluating a system displaying multiple ranked results.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A system displaying multiple ranked results to a real user has precision calculated at every position a relevant document appears in the ranking. Those precision values are averaged into a single per-query ranking score and MAP averaged across many queries reveals overall ranking quality across the whole list.

![A system displaying multiple ranked results to a real user precision calculated at every position a relevant document appears in the ranking those precision values averaged into a single per-query ranking score MAP averaged across many queries revealing overall ranking quality across the whole list](../images/map/1785957693912-144969104.png)

*This end-to-end view is how MAP reveals ranking quality across an entire list of results not just the top one.*

### 5.2 Component interaction

- The next lesson covers NDCG which handles graded relevance where some documents are more useful than others.
- This builds on MRR from the previous lesson and extends its concern for rank to every relevant document.
- Precision at K and Recall at K from earlier in this module supply the precision values that AP averages and the R that it divides by.

### 5.3 Scalability considerations

MAP can be computed automatically across a large evaluation set similar to the other ranking metrics covered nearby.

### 5.4 Where it fits in production

MAP fits any system displaying a list of results like a search results page or a multi-document RAG context where every position's ranking quality matters.

---

## 6. Examples

### 6.1 Beginner example

One query has two relevant documents. The system places them at ranks 1 and 4.

```python
ranking = ["R", "N", "N", "R", "N"]
total_relevant = 2

hits = 0
precisions = []
for rank, label in enumerate(ranking, start=1):
    if label == "R":
        hits += 1
        precisions.append(hits / rank)
        print(f"relevant at rank {rank}: precision so far = {hits}/{rank} = {hits / rank:.2f}")

print("Average precision:", sum(precisions) / total_relevant)

# Output:
# relevant at rank 1: precision so far = 1/1 = 1.00
# relevant at rank 4: precision so far = 2/4 = 0.50
# Average precision: 0.75
```

### 6.2 Intermediate example

Two rankers on the same query with three relevant documents. Ranker one puts one relevant document first and buries the other two. Ranker two starts with a miss but then lists all three together. MRR prefers ranker one while AP prefers ranker two.

```python
def average_precision(retrieved, relevant):
    hits, total = 0, 0.0
    for i, doc in enumerate(retrieved, start=1):
        if doc in relevant:
            hits += 1
            total += hits / i
    return total / len(relevant)


relevant = {"a", "b", "c"}
ranker_one = ["a", "x", "y", "z", "b", "c"]
ranker_two = ["x", "a", "b", "c", "y", "z"]

for name, ranking in [("ranker one", ranker_one), ("ranker two", ranker_two)]:
    first_hit = next(i for i, d in enumerate(ranking, start=1) if d in relevant)
    print(name, "RR =", round(1 / first_hit, 4), "AP =", round(average_precision(ranking, relevant), 4))

# Output:
# ranker one RR = 1.0 AP = 0.6333
# ranker two RR = 0.5 AP = 0.6389
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team compares two ranking models for a job search page that shows twenty results. MRR barely changes but MAP rises from 0.41 to 0.47 because the new model lifts the second and third relevant jobs higher. That matches what users see when they scroll the list.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete implementation of AP and MAP that also skips any query with no relevant documents.

```python
def average_precision(retrieved_docs, relevant_docs):
    relevant_set = set(relevant_docs)
    if not relevant_set:
        return None
    hits, precisions = 0, []
    for i, doc in enumerate(retrieved_docs, start=1):
        if doc in relevant_set:
            hits += 1
            precisions.append(hits / i)
    return sum(precisions) / len(relevant_set)


def mean_average_precision(queries_results):
    scores = [average_precision(retrieved, relevant) for retrieved, relevant in queries_results]
    scores = [s for s in scores if s is not None]
    return sum(scores) / len(scores)


if __name__ == "__main__":
    queries_results = [
        (["doc1", "doc4", "doc2", "doc5"], ["doc1", "doc2"]),
        (["doc7", "doc3", "doc8", "doc9"], ["doc3", "doc6"]),
    ]
    for retrieved, relevant in queries_results:
        print("AP:", round(average_precision(retrieved, relevant), 4))
    print("MAP:", round(mean_average_precision(queries_results), 4))

# Output:
# AP: 0.8333
# AP: 0.25
# MAP: 0.5417
```

### 7.2 Code explanation

- average_precision records hits / i at every rank i holding a relevant document.
- It divides by the size of the relevant set so missed documents lower the score.
- For the first query the hits are at ranks 1 and 3 so AP = (1/1 + 2/3) / 2 = 0.8333.
- For the second query only one of two relevant documents is found at rank 2 so AP = (1/2) / 2 = 0.25 and MAP = (0.8333 + 0.25) / 2 = 0.5417.

### 7.3 Best coding practices

- State which AP definition you use since dividing by R and dividing by the number of relevant found give different numbers.
- Use MAP for systems that display multiple ranked results and not only a single top answer.
- Compute MAP across a representative set of real test queries.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- ranx pytrec_eval and ir-measures compute MAP from a run and qrels file using the TREC definition.
- scikit-learn has average_precision_score in sklearn.metrics. It scores every labelled item so it matches the TREC AP only when all relevant items are in the ranked list.
- TorchMetrics has a RetrievalMAP metric in its retrieval module.

### 8.2 Frameworks

trec_eval from NIST's TREC reports MAP as map and is the reference implementation. Learning to rank libraries such as XGBoost and LightGBM also offer map as an evaluation metric when training ranking models.

### 8.3 Tools

You need relevance labels that cover every relevant document for each query because AP divides by R. Public collections such as the TREC and BEIR datasets provide these labels for practice.

### 8.4 When to use each

Use MAP when the positions of all relevant documents matter and relevance is simply yes or no. Use MRR from the previous lesson when one good answer is enough and NDCG from the next lesson when relevance comes in grades.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Rewards ranking every relevant document high not just the first one.
- Fits a system displaying multiple results not just a single top answer.

### 9.2 Drawbacks

- MAP treats every relevant document as equally important not accounting for varying degrees of relevance.
- It requires knowing the complete relevant set for every test query similar to Recall at K covered earlier.

### 9.3 Trade-offs

MAP trades the ability to weigh varying relevance degrees covered by NDCG next for a simpler binary relevant-or-not calculation.

### 9.4 Common mistakes

- Using MAP for a single answer system where MRR from the previous lesson fits better.
- Mixing AP definitions that divide by R with ones that divide by the number found or by min(R, K).
- Using an incomplete relevant set which makes AP look better than it is.

---

## 10. Best Practices

### 10.1 Industry standards

MAP is a long standing standard in TREC style retrieval evaluation and in recommendation competitions. Many teams now report it next to NDCG.

### 10.2 Optimization techniques

Tune a ranking algorithm specifically to improve MAP when the quality of the full displayed list matters not just the first result.

### 10.3 Performance recommendations

Combine MAP with NDCG covered next when different documents have varying degrees of relevance not just relevant or not.

---

## 11. Real Company Usage

### 11.1 TREC

MAP was the main ranking metric of the TREC ad hoc retrieval tracks run by NIST and trec_eval still prints it first among its summary measures.

### 11.2 Kaggle recommendation contests

Several Kaggle recommendation competitions scored entries with MAP@K. The H&M Personalized Fashion Recommendations competition for example used MAP@12.

### 11.3 LETOR benchmarks

Microsoft's LETOR learning to rank datasets report MAP alongside NDCG and P@K for every baseline model.

### 11.4 XGBoost and LightGBM

Both libraries offer map as an evaluation metric for ranking objectives so models can be tuned directly against it.

### 11.5 Object detection

Computer vision uses a related mean average precision (mAP) where detections are ranked by confidence. COCO and PASCAL VOC report it as the main score.

### 11.6 Search result pages

Teams whose users scan a full page of results generally prefer MAP or NDCG over MRR because the second and third useful results also matter.

### 11.7 Production architecture

A typical setup tracks MAP on a fixed labelled set of queries for every new ranking model and reviews per query AP for the queries that got worse.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a MAP evaluation for a small search or recommendation list such as ranking articles for a set of topics.

### 12.2 Step-by-step implementation

1. Build a set of test queries with known relevant documents.
2. Run your retrieval step and record the ranked list of results for each query.
3. Calculate average precision for each query and average into an overall MAP.
4. Describe how you would tune ranking to improve a low MAP score.

### 12.3 Production-ready approach

A production-ready approach tracks MAP continuously for any multi-result system tuning ranking algorithms to keep the full list high quality.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a ranking algorithm that places one relevant document well but consistently ranks other relevant documents poorly.

### 13.2 Debugging techniques

When MAP is low despite a strong MRR check the ranking of relevant documents beyond just the first one.

### 13.3 Monitoring

Monitor MAP continuously in production especially after a ranking algorithm or embedding model change.

### 13.4 Logging

Log the full ranked result list for every query supporting later average precision analysis.

### 13.5 Security

Ensure ranking logic does not inadvertently surface a sensitive document higher than it should across the full list.

### 13.6 Cost optimization

A higher MAP means users find useful results faster across the full displayed list reducing repeated interaction cost.

---

## 14. Summary

### 14.1 Key takeaways

- AP averages precision at every rank that holds a relevant document and divides by the total number of relevant documents.
- MAP is the mean AP over all queries.
- It treats every relevant document as equally important unlike NDCG in the next lesson.

### 14.2 Important points to remember

- Use MAP specifically for a system displaying multiple ranked results.
- Combine it with NDCG covered next when relevance varies in degree.
- The next lesson covers NDCG weighing how well a ranking matches varying degrees of real relevance.

### 14.3 Quick revision

MAP measures ranking quality across every relevant document in a list not just the first one fitting any system displaying multiple results. The next lesson covers NDCG weighing how well a ranking matches varying degrees of real relevance.

