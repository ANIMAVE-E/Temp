# Embedding Drift

*AI Engineer › RAG & Vector Search › Embeddings* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/embedding-drift

The previous lesson covered embedding fine tuning and how to measure a model on a held out evaluation set. This final lesson of the Embeddings module covers embedding drift. It explains why retrieval that scored well at launch can quietly get worse months later and how to catch it.

![Embeddings at time one shifting as data or the model changes becoming inconsistent by time two](../images/embedding-drift/1785844778294-370476324.png)

*This is exactly what embedding drift is: embeddings gradually becoming inconsistent as the underlying data or model changes over time.*

---

## 1. Introduction

### 1.1 What is it?

Embedding drift is a mismatch that grows over time between the vectors in your index and the vectors your system now produces or needs. It shows up as falling retrieval quality even though no code changed.

It has two main forms. Data drift: the documents or the user queries change so the stored vectors no longer cover what people ask. Model drift: the embedding model or its preprocessing changes so new query vectors live in a different space from the old stored vectors. Note that a fixed model gives the same vector for the same text every time. The model itself does not slowly change. What changes is the data around it or a version you swapped in.

### 1.2 Why does it exist?

Embedding drift exists because the world keeps moving. New products and new slang and new regulations appear. Users start asking in Hinglish or in a new format. Meanwhile engineers upgrade models and tokenisers and text cleaning code. Any of these can push new vectors away from the ones stored in the index.

### 1.3 Why should you learn it?

Drift is silent. Search still returns results and nothing crashes. Only the quality drops. Learning to measure it closes the Embeddings module with the habits you need to run a RAG system for months and not just for a demo.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A map that was accurate years ago can quietly become outdated as roads and buildings change even though nothing about the map itself seems obviously wrong. Embedding drift causes this same quiet gradual mismatch between a model and the world it was trained to represent.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team notices retrieval quality has quietly declined months after launch without any obvious code change. Embedding drift explains this since the underlying content and query patterns have likely shifted since the model was last evaluated.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without understanding embedding drift a team might assume a well-performing model at launch will stay well-performing forever missing a gradual decline until it becomes a serious problem.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Embedding drift | A growing mismatch between stored vectors and the vectors or data the system now sees |
| Data drift | The documents or user queries change their topics or vocabulary or style |
| Model drift | The embedding model or preprocessing changes so new vectors no longer match old ones |
| Baseline | Scores and statistics recorded at launch to compare against later |
| Centroid | The average of many vectors. Comparing centroids over time shows if the data is moving |
| Model versioning | Storing which model version produced each vector so mixed versions can be found |

### 3.2 Fundamental principles

Drift can come from three places: the content vocabulary changing or the model version being updated or user query patterns shifting. The first and third are data drift. The second is model drift and it is the most dangerous because vectors from two different models cannot be compared at all.

![Embedding drift coming from content vocabulary evolving the model version being updated or user query patterns shifting](../images/embedding-drift/1785788567788-153096223.png)

*These distinct causes are exactly what a team needs to watch for when monitoring an embedding model's ongoing health.*

### 3.3 Important components

- A fixed evaluation set of queries with known relevant documents like the one built in the previous lesson. Refresh it with recent real queries from time to time.
- A baseline: recall at k on that set plus simple statistics such as the average top 1 similarity score and the query centroid.
- Metadata on every stored vector naming the model and version that produced it.
- A scheduled job that recomputes these numbers and alerts when they move too far.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Establish a baseline evaluation score when an embedding model is first deployed.
> - Periodically re-run the same evaluation set against the live system.
> - Compare current scores against the historical baseline.
> - Investigate and address any meaningful decline detected.

### 4.2 Internal processing

Two signals move when drift happens. First the vectors themselves: the centroid of this month's queries moves away from last quarter's centroid. Second the scores: the best match for each query gets a lower similarity score because the index has nothing close to what people now ask. Both can be tracked without any labels.

Labels are still needed to confirm the impact. Only a labelled evaluation set tells you whether recall actually fell.

![Retrieval quality being strong at launch but potentially quietly degrading months later without monitoring](../images/embedding-drift/1785788569349-184172255.png)

*This silent degradation is exactly why ongoing monitoring not just one-time evaluation matters for long-term system health.*

### 4.3 Data flow

Logged query vectors and their top scores flow into a statistics job. The labelled evaluation set flows through the live retriever on a schedule. Both results are compared with the stored baseline and any large change raises an alert.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Re-running the evaluation set periodically and comparing results against historical baseline scores helps detect meaningful degradation early before it becomes a larger problem.

![Re-running the evaluation set periodically comparing against historical baseline scores and detecting meaningful degradation early](../images/embedding-drift/1785788570836-651319108.png)

*This periodic re-evaluation is exactly the practical process that catches embedding drift before it seriously harms the user experience.*

### 5.2 Component interaction

- Drift detection reuses the evaluation set and metrics from the previous lesson and runs them on a schedule.
- It closes the Embeddings module. Everything from dense embeddings to fine tuning ends up depending on this monitoring.
- Vector databases covered in the next module store metadata such as the model version with each vector. That makes a clean re embed and switch possible.

### 5.3 Scalability considerations

Statistics on query vectors are cheap and can run daily on a sample. A full labelled evaluation is slower so weekly is common. Re embedding a large corpus is the expensive fix so build the new index next to the old one and switch only when it is complete.

### 5.4 Where it fits in production

Mature production RAG systems build embedding drift monitoring into their ongoing operations not treating evaluation as a one-time launch activity.

---

## 6. Examples

### 6.1 Beginner example

Compare the centroid of queries from two months. The numbers here are simulated: June queries mix in a new topic.

```python
import numpy as np

rng = np.random.default_rng(42)
dim = 384

def normalise(m):
    return m / np.linalg.norm(m, axis=1, keepdims=True)

topic_old = rng.normal(size=dim)
topic_new = rng.normal(size=dim)

march_queries = normalise(topic_old + rng.normal(scale=2.0, size=(500, dim)))
june_queries = normalise(0.6 * topic_old + 0.4 * topic_new + rng.normal(scale=2.0, size=(500, dim)))

def centroid(m):
    c = m.mean(axis=0)
    return c / np.linalg.norm(c)

similarity = float(centroid(march_queries) @ centroid(june_queries))
print(f"cosine between March and June query centroids: {similarity:.3f}")
print(f"centroid drift (1 - cosine): {1 - similarity:.3f}")
```

Output:

```text
cosine between March and June query centroids: 0.804
centroid drift (1 - cosine): 0.196
```

A cosine near 1 means the average query has not moved. Here it moved a lot. Track this number weekly and look at the actual queries when it jumps.

### 6.2 Intermediate example

Compare the distribution of top 1 similarity scores from launch with this week using a Kolmogorov Smirnov test from SciPy. The scores are simulated.

```python
import numpy as np
from scipy.stats import ks_2samp

rng = np.random.default_rng(7)

baseline_top1 = rng.normal(loc=0.62, scale=0.08, size=2000)
this_week_top1 = rng.normal(loc=0.55, scale=0.10, size=2000)

result = ks_2samp(baseline_top1, this_week_top1)
low_baseline = np.mean(baseline_top1 < 0.45)
low_now = np.mean(this_week_top1 < 0.45)

print(f"mean top-1 score: {baseline_top1.mean():.3f} -> {this_week_top1.mean():.3f}")
print(f"queries with top-1 below 0.45: {low_baseline:.1%} -> {low_now:.1%}")
print(f"KS statistic: {result.statistic:.3f}  p-value: {result.pvalue:.2e}")
```

Output:

```text
mean top-1 score: 0.617 -> 0.550
queries with top-1 below 0.45: 1.7% -> 16.2%
KS statistic: 0.307  p-value: 1.32e-83
```

The share of queries with a weak best match jumped from under 2 percent to about 16 percent. That usually means users ask about things the corpus does not cover well. With thousands of queries the p value will almost always be tiny so judge the size of the change and not just the p value.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Model drift is common when a team moves to a newer embedding model. OpenAI for example released text-embedding-3-small and text-embedding-3-large as new models next to text-embedding-ada-002. Vectors from ada-002 cannot be compared with vectors from the new models so moving to them means re embedding the whole corpus.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete drift check that does two things. It refuses to search when the query model does not match the model recorded on the index. It also compares recall at 5 on an evaluation set with the launch baseline. The vectors are simulated so the example runs anywhere.

```python
import numpy as np

def recall_at_k(query_vecs, doc_vecs, relevant, k=5):
    scores = query_vecs @ doc_vecs.T
    top_k = np.argsort(-scores, axis=1)[:, :k]
    hits = [relevant[i] in top_k[i] for i in range(len(relevant))]
    return float(np.mean(hits))

def drift_report(index_meta, query_model, recall_now, baseline, max_drop=0.05):
    problems = []
    if index_meta["model"] != query_model:
        problems.append(f"index built with {index_meta['model']} but queries use {query_model}")
    drop = baseline["recall@5"] - recall_now
    if drop > max_drop:
        problems.append(f"recall@5 fell from {baseline['recall@5']:.2f} to {recall_now:.2f}")
    return problems or ["no drift detected"]

rng = np.random.default_rng(0)
docs = rng.normal(size=(200, 64))
docs /= np.linalg.norm(docs, axis=1, keepdims=True)
relevant = rng.integers(0, 200, size=50)

queries = docs[relevant] + rng.normal(scale=0.3, size=(50, 64))
queries /= np.linalg.norm(queries, axis=1, keepdims=True)

recent_queries = docs[relevant] + rng.normal(scale=0.4, size=(50, 64))
recent_queries /= np.linalg.norm(recent_queries, axis=1, keepdims=True)

baseline = {"recall@5": recall_at_k(queries, docs, relevant)}
index_meta = {"model": "all-MiniLM-L6-v2"}

print("baseline:", baseline)
print("week 1:", drift_report(index_meta, "all-MiniLM-L6-v2", recall_at_k(queries, docs, relevant), baseline))
print("week 9:", drift_report(index_meta, "all-MiniLM-L6-v2", recall_at_k(recent_queries, docs, relevant), baseline))
print("model swap:", drift_report(index_meta, "bge-small-en-v1.5", baseline["recall@5"], baseline))
```

Output:

```text
baseline: {'recall@5': 0.88}
week 1: ['no drift detected']
week 9: ['recall@5 fell from 0.88 to 0.52']
model swap: ['index built with all-MiniLM-L6-v2 but queries use bge-small-en-v1.5']
```

### 7.2 Code explanation

- recall_at_k scores every query against every document and checks if the relevant document is in the top k.
- drift_report first checks the model name stored with the index. A mismatch is always an error and not a small drift.
- It then compares recall at 5 with the baseline and flags a drop larger than max_drop.
- Week 9 uses noisier queries to simulate users asking in a new way. A fixed evaluation set would not catch this. That is why the set must be refreshed with recent real queries.

### 7.3 Best coding practices

- Run the check on a schedule rather than relying on someone remembering.
- Pick max_drop from the normal week to week variation of your own metric.
- Store the model name and version with every vector and with the index.
- Refresh the evaluation set each quarter with recent real queries.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- NumPy and SciPy for centroids and score statistics and tests such as ks_2samp.
- Evidently AI which has embedding drift checks for comparing two sets of vectors.
- Prometheus and Grafana for storing and charting drift numbers over time.
- Airflow or a simple cron job to schedule the checks.

### 8.2 Frameworks

ML monitoring platforms such as Arize Phoenix and WhyLabs and Evidently track embedding distributions and show drift charts. The same checks can be written in a few lines of NumPy as shown above.

### 8.3 Tools

Projection plots such as UMAP of old and new query vectors help a person see which new cluster of questions appeared.

### 8.4 When to use each

Use vector and score statistics for a cheap daily signal. Use the labelled evaluation set weekly to confirm real impact. Use model version checks on every request because a mismatch breaks search completely.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Catches falling retrieval quality before many users notice.
- Points to the cause: new topics in the data or a model mismatch.
- Gives confidence when upgrading the embedding model.

### 9.2 Drawbacks

- Requires ongoing effort to maintain and periodically run the evaluation process.
- Addressing detected drift like re-embedding a knowledge base can require significant additional work.

### 9.3 Trade-offs

Vectors from an old model version are not comparable with vectors from a new one. Upgrading the model therefore means re embedding the whole knowledge base. The trade off is the cost of that re embed against the quality gain of the new model.

![Embeddings from an old model version potentially not being comparable when a new model version releases requiring re-embedding everything to stay consistent](../images/embedding-drift/1785788572338-811470184.png)

*This exact scenario is one specific common trigger for embedding drift tied directly to model versioning changes.*

### 9.4 Common mistakes

- Treating evaluation as a one time launch activity.
- Upgrading the embedding model for queries without re embedding the stored documents.
- Changing text cleaning or chunking code without re embedding. This is model drift in disguise.
- Alerting on p values alone which are always tiny with large samples.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to version every embedding and to run scheduled drift checks with alerts. A model upgrade is treated as a migration: build a new index then evaluate it then switch.

### 10.2 Optimization techniques

Compute drift statistics on a random sample of a few thousand queries per day. That is enough to see a real shift and costs almost nothing.

### 10.3 Performance recommendations

Refresh the evaluation set periodically as well ensuring it continues to reflect real current usage patterns.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI gives each embedding model a fixed name such as text-embedding-3-small. A new model gets a new name. So your vectors only change when you choose to switch and the switch means re embedding.

### 11.2 Evidently AI

Evidently is an open source monitoring library that includes methods to detect drift between two sets of embeddings.

### 11.3 Arize

Arize's open source Phoenix tool plots embeddings over time and highlights clusters of new or poorly served queries.

### 11.4 Pinecone and Qdrant

Vector databases let you attach metadata such as the model version to each vector. They also support aliases or separate indexes so a fully re embedded index can replace the old one in one step.

### 11.5 Production architecture

A typical production system logs query vectors and top scores. It runs daily statistics and a weekly labelled evaluation and stores the model version on every vector. It handles model upgrades as a blue green index switch.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small drift monitor for a RAG system that tracks query centroids and top 1 scores and recall at 5 and alerts when they move.

### 12.2 Step-by-step implementation

- Embed a corpus and a labelled evaluation set and record the baseline recall at 5 and the average top 1 score.
- Store the model name with the index.
- Create a second batch of queries on a new topic to simulate drift.
- Recompute centroid drift and the share of weak top 1 scores and recall at 5.
- Raise an alert if any number crosses its threshold. Then try querying with a different model name and confirm the version check blocks it.

### 12.3 Production-ready approach

A production ready approach schedules the checks and sends alerts to the team channel. It keeps a written runbook: add missing content for data drift and re embed into a new index for model drift.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bug is a partial migration. Half the documents are re embedded with the new model and half are not so search quality becomes random. Another is a silent change in preprocessing such as lowercasing that changes every new vector.

### 13.2 Debugging techniques

If answer quality is falling first check the model and version of the query encoder and the index. Then look at queries with the lowest top 1 scores. They usually show the topic the corpus is missing.

### 13.3 Monitoring

Chart the centroid drift and the share of weak top 1 scores and recall at 5 over time. Alert on sustained changes rather than one bad day.

### 13.4 Logging

Log the model version and the top k scores and a hash of the preprocessing config with every retrieval. This makes the cause of a drift easy to find later.

### 13.5 Security

Ensure any re-embedding process triggered by drift correction maintains the same access control and metadata integrity as the original ingestion.

### 13.6 Cost optimization

Catching drift early through regular monitoring avoids the larger cost of addressing seriously degraded retrieval quality after it has already affected many users.

---

## 14. Summary

### 14.1 Key takeaways

- Embedding drift is a growing mismatch between stored vectors and current data or models.
- Data drift comes from changing content and queries. Model drift comes from model or preprocessing changes.
- Track vector statistics and score distributions and recall on a refreshed evaluation set.

### 14.2 Important points to remember

- This wraps up the Embeddings module from what embeddings are to monitoring them in production.
- A model version change always requires re embedding the whole knowledge base.
- The next module covers vector databases which store and search these embeddings at scale.

### 14.3 Quick revision

Embedding drift is a growing mismatch between the vectors in your index and the data or model your system now uses. Watch query centroids and top 1 scores and recall on a fresh evaluation set. Version every vector and re embed on any model change. This wraps up the Embeddings module. The next module covers vector databases.

