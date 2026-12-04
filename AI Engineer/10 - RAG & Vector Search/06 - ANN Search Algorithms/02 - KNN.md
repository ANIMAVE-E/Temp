# KNN

*AI Engineer › RAG & Vector Search › ANN Search Algorithms* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/knn

The previous lesson covered brute force search comparing a query against every stored vector. This lesson covers KNN short for K nearest neighbors that formalizes finding the K closest vectors to a query.

![A query with distances to all vectors computed and ranked returning the K closest](../images/knn/1785844891568-54585027.png)

*This is exactly what KNN does: it finds the K closest vectors to a query by computing and ranking distances.*

---

## 1. Introduction

### 1.1 What is it?

KNN or k nearest neighbours means finding the k points in a dataset that are closest to a query point under a chosen distance or similarity measure. In vector search KNN is the query itself. Give me the k most similar chunks. In machine learning KNN is also a simple classifier that labels a new point by a vote among its k nearest labelled points.

### 1.2 Why does it exist?

Almost every retrieval question is a KNN question. A RAG system wants the k chunks closest to the question. A recommender wants the k products closest to what a user liked. Returning several neighbours rather than one gives the next step such as an LLM or a reranker more evidence to work with.

### 1.3 Why should you learn it?

Every vector database API has a k parameter often called top_k or limit. Choosing k the distance metric and exact versus approximate search changes answer quality latency and cost. Understanding KNN makes those choices deliberate instead of copied defaults.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A new student in Kota wants to know which coaching batch to join. Asking only the one senior who lives closest can be misleading if that senior had an unusual experience. Asking the five nearest seniors and going with the majority is more reliable. Asking fifty seniors from all over the city brings in people whose situation is nothing like yours. Choosing k is exactly this balance.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A customer support team wants to route each new ticket to the right queue. They embed 50000 past tickets that already have a queue label. For a new ticket they find its 5 nearest past tickets and send it to the queue most of them belong to. No model training is needed and adding new labelled tickets improves routing immediately.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> KNN gives a precise definition of the right answer for similarity search. The k truly closest points under a stated metric. Approximate methods in the following lessons are measured by how many of these true neighbours they return so KNN is the yardstick for the whole module.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| KNN | K nearest neighbours. The k points closest to a query under a metric |
| K | How many neighbours to return or to use for a vote |
| Distance metric | Euclidean distance cosine distance or negative dot product used to measure closeness |
| Cosine distance | 1 minus cosine similarity. 0 means same direction |
| Exact KNN | The true k nearest found by checking every point as in brute force |
| Approximate KNN or ANN | A fast search that returns most but not always all of the true k nearest |
| KNN classifier | Predicts a label by majority or distance weighted vote of the k nearest labelled points |
| Recall@k | The share of the true k nearest that a search returns |

### 3.2 Fundamental principles

Given a query point KNN finds its closest neighbours such as Neighbor 1 Neighbor 2 and Neighbor 3 while ignoring vectors that are far away. The answer depends on both k and the metric. For normalised vectors Euclidean distance and cosine distance give the same order because the squared Euclidean distance equals 2 minus 2 times the cosine similarity. For unnormalised vectors they can disagree.

![A query point with Neighbor 1 Neighbor 2 and Neighbor 3 selected as close and a far vector not selected](../images/knn/1785790008468-953483720.png)

*This selection of only the closest points is exactly what defines the K nearest neighbors for a given query.*

### 3.3 Important components

- The query point embedded with the same model as the dataset.
- A distance metric that matches how the embedding model was trained. Most text embedding models expect cosine or dot product.
- The value of k which sets how many results come back or how many neighbours vote.
- A search method that is either exact such as brute force or approximate such as HNSW.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Embed or prepare the query point the same way as the stored points.
> - Compute the distance from the query to each candidate point.
> - Keep the k candidates with the smallest distance.
> - For search return them in order. For classification take a majority or distance weighted vote of their labels.

### 4.2 Internal processing

Choosing a small K makes results sensitive to noise since a single unusual point can dominate. Choosing a large K produces smoother results but pulls in points that are not really similar. For classification an odd k avoids ties between two classes. For RAG k is the number of chunks sent to the LLM. Too small and the answer may be missing. Too large and irrelevant chunks dilute the prompt and raise token cost.

![Choosing K with small K being sensitive to noise and large K being smoother but possibly missing fine detail](../images/knn/1785790009986-322113879.png)

*This trade-off in choosing K directly affects how KNN behaves in both search and classification tasks.*

### 4.3 Data flow

Brute force search from the previous lesson computes every distance and keeps the k smallest so it is the exact way to answer a KNN query. Tree structures such as k-d trees and ball trees speed up exact KNN in low dimensions but for embeddings with hundreds of dimensions they lose their advantage and brute force or ANN is used instead.

![Brute force search computing all distances resulting in the KNN result of top K closest points](../images/knn/1785790011433-126982275.png)

*This relationship makes clear that brute force search is simply one specific way of computing KNN results.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

In a classification setting a new data point finds its K nearest neighbours and then uses a majority vote among their labels or an average of their values to make a prediction. Training is just storing the labelled points so new examples help straight away. Prediction is the expensive part because it is a KNN search each time.

![A new data point finding its K nearest neighbors using majority vote or average and producing a predicted label or value](../images/knn/1785790012999-853897650.png)

*This classification use case shows that KNN extends well beyond search into prediction tasks as well.*

### 5.2 Component interaction

- KNN uses the distance metrics covered in the embeddings module.
- Brute force from the previous lesson is the exact method to compute KNN.
- ANN covered in the next lesson returns approximate KNN results much faster.
- Rerankers in later modules often take a larger k from KNN search and reorder it to pick the final few chunks.

### 5.3 Scalability considerations

Exact KNN costs N times d per query just like brute force. In very high dimensions with random data all distances start to look alike which is called the curse of dimensionality. Real embeddings have much more structure than random data so KNN still works well but exact search becomes too slow at scale and that is why ANN methods exist.

### 5.4 Where it fits in production

KNN is the goal behind semantic search RAG retrieval recommendation similar item widgets duplicate detection and simple classifiers such as ticket routing. Most production systems compute it approximately with an ANN index and check recall against exact KNN offline.

---

## 6. Examples

### 6.1 Beginner example

Finding the 3 nearest neighbours of the point (2, 2) among six 2D points by hand with Euclidean distance.

```python
import numpy as np

points = {
    "A": (1, 1), "B": (2, 1), "C": (4, 3),
    "D": (5, 5), "E": (1, 2), "F": (6, 1),
}
query = np.array([2, 2])

distances = {name: float(np.linalg.norm(np.array(p) - query)) for name, p in points.items()}
for name, d in sorted(distances.items(), key=lambda item: item[1]):
    print(f"{name} {points[name]} distance {d:.2f}")

k = 3
nearest = sorted(distances, key=distances.get)[:k]
print("3 nearest neighbours:", nearest)

```

Output:

```text
B (2, 1) distance 1.00
E (1, 2) distance 1.00
A (1, 1) distance 1.41
C (4, 3) distance 2.24
F (6, 1) distance 4.12
D (5, 5) distance 4.24
3 nearest neighbours: ['B', 'E', 'A']
```

B and E are tied at distance 1. Real systems break ties by a fixed rule such as lower id first so results stay stable between runs.

### 6.2 Intermediate example

Using KNN as a classifier with scikit-learn on the built in iris dataset and checking how k changes cross validated accuracy.

```python
from sklearn.datasets import load_iris
from sklearn.model_selection import cross_val_score
from sklearn.neighbors import KNeighborsClassifier
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

X, y = load_iris(return_X_y=True)

for k in [1, 3, 5, 15, 50]:
    model = make_pipeline(StandardScaler(), KNeighborsClassifier(n_neighbors=k))
    score = cross_val_score(model, X, y, cv=5).mean()
    print(f"k={k:<3} mean accuracy {score:.3f}")

```

Output:

```text
k=1   mean accuracy 0.947
k=3   mean accuracy 0.953
k=5   mean accuracy 0.960
k=15  mean accuracy 0.940
k=50  mean accuracy 0.873
```

Very small k reacts to noise and very large k blurs the classes together. The best value sits in between and must be found by validation. StandardScaler matters here because the raw features have different ranges and KNN depends directly on distances.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> LangChain retrievers built with as_retriever return 4 documents by default for similarity search and teams set search_kwargs with k to change it. A common pattern is to retrieve 20 to 50 neighbours from the vector store and rerank them down to the best 3 to 5 for the LLM prompt.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example of KNN search and KNN classification for routing support tickets. It supports cosine and Euclidean distance and is checked against scikit-learn.

```python
from collections import Counter

import numpy as np
from sklearn.neighbors import NearestNeighbors

def knn_search(query, vectors, k, metric="cosine"):
    if metric == "cosine":
        unit = vectors / np.linalg.norm(vectors, axis=1, keepdims=True)
        distances = 1 - unit @ (query / np.linalg.norm(query))
    else:
        distances = np.linalg.norm(vectors - query, axis=1)
    nearest = np.argsort(distances, kind="stable")[:k]
    return nearest, distances[nearest]

def knn_classify(query, vectors, labels, k):
    nearest, _ = knn_search(query, vectors, k)
    votes = Counter(str(labels[i]) for i in nearest)
    return votes.most_common(1)[0][0], dict(votes)

rng = np.random.default_rng(5)
topics = ["refund", "delivery", "account"]
centres = {t: rng.normal(size=16) for t in topics}
vectors = np.array([centres[t] + 0.9 * rng.normal(size=16) for t in topics for _ in range(30)])
labels = np.array([t for t in topics for _ in range(30)])

new_ticket = centres["delivery"] + 0.9 * rng.normal(size=16)

nearest, distances = knn_search(new_ticket, vectors, k=5)
for i, d in zip(nearest, distances):
    print(f"ticket {i:>2}  {labels[i]:<9} cosine distance {d:.3f}")

print("Prediction with k=5:", knn_classify(new_ticket, vectors, labels, k=5))

sk = NearestNeighbors(n_neighbors=5, metric="cosine", algorithm="brute").fit(vectors)
_, sk_nearest = sk.kneighbors([new_ticket])
print("Same neighbours as scikit-learn:", sk_nearest[0].tolist() == nearest.tolist())

```

Output:

```text
ticket 66  account   cosine distance 0.251
ticket 54  delivery  cosine distance 0.301
ticket 33  delivery  cosine distance 0.302
ticket 59  delivery  cosine distance 0.350
ticket 44  delivery  cosine distance 0.351
Prediction with k=5: ('delivery', {'account': 1, 'delivery': 4})
Same neighbours as scikit-learn: True
```

### 7.2 Code explanation

- The data is 90 fake ticket embeddings in three topics made by adding noise around a centre for each topic.
- knn_search computes all distances in one step and uses a stable sort so tied distances keep a fixed order.
- The single nearest ticket belongs to the account topic. With k equal to 1 the new delivery ticket would be routed wrongly.
- With k equal to 5 four of the neighbours are delivery tickets so the vote picks delivery. This is why k larger than 1 is more robust.
- scikit-learn NearestNeighbors with the cosine metric and brute algorithm returns the same neighbours.

### 7.3 Best coding practices

- Pick the metric the embedding model was trained for and normalise vectors when you use cosine.
- Tune k on a validation set rather than using a default.
- Use an odd k for two class votes or weight votes by distance.
- Scale raw numeric features before KNN classification. Embeddings are usually already normalised.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn NearestNeighbors KNeighborsClassifier and KNeighborsRegressor with brute k-d tree and ball tree algorithms.
- FAISS whose search method takes k and returns distances and ids for each query.
- Vector databases such as Qdrant Milvus Weaviate and Chroma whose search calls take a limit or n_results.
- pgvector where a KNN query is ORDER BY a distance operator such as cosine distance with LIMIT k.

### 8.2 Frameworks

In LangChain and LlamaIndex k appears as search_kwargs k or similarity_top_k. These values are passed to the vector store KNN query so tuning them is tuning KNN.

### 8.3 Tools

Projection tools such as UMAP or t-SNE plots and the TensorFlow Embedding Projector help you look at a query and its neighbours in 2D. They are good for spotting obviously wrong neighbours though 2D plots distort real distances.

### 8.4 When to use each

Use exact KNN through brute force or scikit-learn for small datasets evaluation and ground truth. Use approximate KNN through an ANN index for large collections. Use KNeighborsClassifier when you need a quick baseline classifier on embeddings.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Simple to understand with no training step for classification.
- Returns several related items which suits search recommendations and RAG.
- New data is usable immediately.
- Works with any metric that suits the data.

### 9.2 Drawbacks

- Exact KNN gets slow as the dataset grows.
- Results depend heavily on k and on the metric.
- Unscaled features or unnormalised vectors can distort neighbours.
- Prediction cost is paid at query time not at training time.

### 9.3 Trade-offs

A smaller k gives sharper results that react to noise while a larger k gives smoother more stable results that include less similar items. Exact KNN gives perfect neighbours at linear cost while approximate KNN gives most of them at a fraction of the cost.

### 9.4 Common mistakes

- Using k equal to 1 for classification and trusting a single noisy neighbour.
- Using Euclidean distance on unnormalised embeddings from a model trained for cosine similarity.
- Sending a large k of chunks to an LLM and paying for irrelevant context.
- Forgetting feature scaling so one large valued feature decides every distance.

---

## 10. Best Practices

### 10.1 Industry standards

Choose k with a validation set measure recall@k of retrieval and keep the metric consistent between indexing and querying. Store the embedding model and metric with each collection.

### 10.2 Optimization techniques

Retrieve a larger k cheaply and rerank to a small final k. Use distance weighted votes for classification. Use ANN indexes from the next lessons once exact KNN is too slow.

### 10.3 Performance recommendations

Benchmark answer quality and latency for several k values such as 3 5 10 and 20 on real queries before fixing k in production.

---

## 11. Real Company Usage

### 11.1 Google

### 11.1 scikit-learn

scikit-learn provides NearestNeighbors KNeighborsClassifier and KNeighborsRegressor and chooses between brute force k-d tree and ball tree search with its algorithm parameter.

### 11.2 FAISS from Meta

FAISS answers KNN queries with index.search which takes a batch of queries and k and returns the k distances and ids for each query for both exact and approximate indexes.

### 11.3 Elasticsearch

Elasticsearch kNN search takes k for the number of results and num_candidates for how many candidates each shard examines. Raising num_candidates moves results closer to exact KNN at higher cost.

### 11.4 OpenSearch

OpenSearch has a k-NN plugin with a knn query type that supports exact scoring and approximate search with engines such as FAISS and Lucene HNSW.

### 11.5 pgvector

pgvector expresses KNN as plain SQL ordering by a distance operator such as the cosine distance operator and taking LIMIT k rows.

### 11.6 LangChain retrievers

Vector store retrievers in LangChain return 4 documents by default for similarity search and expose k through search_kwargs so every RAG chain built on them is a KNN query underneath.

A typical production system runs approximate KNN with a generous k against an ANN index applies metadata filters reranks the candidates and passes the best few to the LLM. Offline jobs compare the ANN results with exact KNN to track recall.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a KNN ticket router on real text and measure how k and the distance metric affect accuracy.

### 12.2 Step-by-step implementation

1. Collect or write 300 short support messages labelled with one of three queues.
2. Embed them with a small sentence-transformers model and normalise the vectors.
3. Split into training and test sets and classify the test set with the knn_classify function from section 7.
4. Try k values of 1 3 5 9 and 15 with cosine and Euclidean distance and record accuracy.
5. Compare your best result with scikit-learn KNeighborsClassifier using weights set to distance.

### 12.3 Production-ready approach

In production choose k from validation results use an ANN index for speed keep a labelled evaluation set and re-tune k when the data or embedding model changes.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are a different metric at query time than at indexing time unnormalised vectors with cosine assumptions and an off by one when the query point itself is in the dataset and comes back as its own nearest neighbour.

### 13.2 Debugging techniques

If neighbours look wrong print the distances for the top results and compare them with a direct NumPy calculation. Check vector norms and confirm the query was embedded with the same model and preprocessing as the data.

### 13.3 Monitoring

Track the distance of the top result over time. A rising distance means queries are drifting away from what the index contains and the collection may need new content.

### 13.4 Logging

Log k the metric the returned ids and their distances for sampled queries so you can reproduce and debug poor answers later.

### 13.5 Security

Apply access filters inside the KNN query not after it so a user never receives neighbours they cannot see and so filtering does not leave fewer than k results.

### 13.6 Cost optimization

A larger k costs more search time more reranking and more LLM tokens. Find the smallest k that keeps answer quality and use a reranker instead of a very large final k.

---

## 14. Summary

### 14.1 Key takeaways

- KNN finds the k closest points to a query under a distance or similarity metric.
- Brute force gives exact KNN and ANN gives approximate KNN much faster.
- Small k is precise but noisy and large k is stable but less specific.
- KNN also works as a simple classifier through a vote of the k nearest labelled points.

### 14.2 Important points to remember

- Keep the metric and normalisation consistent between indexing and querying.
- Tune k with validation data and consider retrieving more then reranking.
- The next lesson covers ANN which approximates KNN for much faster search at scale.

### 14.3 Quick revision

KNN defines the task of finding the k closest points to a query using a metric such as cosine distance. Brute force computes it exactly and a vote among neighbours turns it into a classifier. The choice of k and metric shapes the results. The next lesson covers ANN which approximates KNN to make search fast at large scale.

