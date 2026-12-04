# Similarity Metrics

*AI Engineer › RAG & Vector Search › Embeddings* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/rag-vector-search/similarity-metrics

The previous lesson covered embedding dimensions and how vector size affects quality and cost. This lesson covers similarity metrics. These are the formulas that turn two embedding vectors into one score that tells you how close they are in meaning. We cover the three metrics you will meet everywhere: cosine similarity and dot product and Euclidean distance.

![Vector A and vector B compared to see how close they are producing a similarity score](../images/similarity-metrics/1785844768593-551679155.png)

*This is exactly what similarity metrics do: they turn a comparison between two vectors into a single usable score.*

---

## 1. Introduction

### 1.1 What is it?

A similarity metric is a formula that takes two embedding vectors and returns one number saying how alike they are. Some metrics return a similarity where a higher number means closer. Others return a distance where a lower number means closer. Cosine similarity and dot product are similarities. Euclidean distance is a distance.

An embedding vector is just a list of numbers such as [0.12 0.80 0.33]. Think of it as an arrow from the origin. Two arrows that point the same way carry similar meaning. The metric decides how to measure that closeness: by the angle between the arrows or by the gap between their tips.

### 1.2 Why does it exist?

Similarity metrics exist because embeddings alone are just numbers. A model can map the sentence about refunds and the question about refunds to nearby points. Still something has to say what nearby means in a precise way so that a computer can compare millions of vectors and decide which ones are most alike.

### 1.3 Why should you learn it?

Every retrieval match in a RAG system is decided by a similarity metric. If you pick a metric that does not match how your embedding model was trained then your rankings can be wrong even with a strong model. Knowing how each metric behaves also explains settings you will see in every vector database in the next module.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Comparing two locations on a map by measuring the distance between them gives a precise useful sense of how close they actually are. Similarity metrics give embeddings this same precise mathematical sense of closeness in meaning.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team has embeddings for a query and for every document in their knowledge base but needs a concrete way to rank documents by relevance. Similarity metrics solve this by producing a comparable score for every document against the query.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a similarity metric having embeddings alone would not be enough since nothing would define how to actually turn two vectors into a usable comparison.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Similarity metric | A formula that measures how alike two vectors are |
| Similarity score | A number where higher means more alike (cosine and dot product) |
| Distance | A number where lower means more alike (Euclidean distance) |
| Norm (length) | The length of a vector: the square root of the sum of its squared values |
| Normalised vector | A vector scaled so that its length is exactly 1 |
| Ranking | Ordering candidates by score so the best matches come first |

### 3.2 Fundamental principles

Vector A and vector B go through a similarity metric and come out as one number. The three common metrics measure different things.

- Cosine similarity = (A · B) / (|A| × |B|). It measures only the angle between the vectors. The result runs from -1 (opposite) through 0 (unrelated) to 1 (same direction). Vector length does not matter.
- Dot product = A · B = a1×b1 + a2×b2 + ... It grows with both the angle and the lengths of the vectors. A long vector pointing roughly the right way can beat a short vector pointing exactly the right way.
- Euclidean distance = square root of the sum of (ai − bi)². It is the straight line gap between the two arrow tips. Zero means identical and larger means further apart.

A key fact links them. When both vectors are normalised to length 1 the dot product equals the cosine similarity. The squared Euclidean distance then equals 2 − 2 × cosine. So all three metrics give the same ranking on normalised vectors. They only disagree when vector lengths differ.

![Vector A and vector B going through a similarity metric producing a single number indicating how similar they are](../images/similarity-metrics/1785787994432-369411871.png)

*This single-number output is exactly what makes similarity metrics so useful for ranking and comparison.*

### 3.3 Important components

- Two embedding vectors produced by the same embedding model. Vectors from different models live in different spaces and must never be compared.
- The metric formula: cosine similarity or dot product or Euclidean distance.
- The direction of the score: higher is better for similarities and lower is better for distances.
- The resulting score which is used to rank candidates by relevance.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Compute embeddings for both the query and every candidate document.
> - Apply a chosen similarity metric to compare the query embedding against each candidate.
> - Collect the resulting similarity scores for every candidate.
> - Rank candidates by their scores and return the top matches.

### 4.2 Internal processing

Under the hood each metric is a few multiply and add steps per dimension. For 384 dimensional vectors a dot product is 384 multiplications and 383 additions. Cosine similarity adds two vector lengths and a division. Euclidean distance subtracts each pair of values and squares and sums them before a square root.

Because a dot product is the cheapest operation many systems normalise every vector once when it is stored. After that a plain dot product gives exactly the cosine similarity at the lowest cost. This is why vector databases often recommend normalising embeddings and using dot product or inner product search.

![Similarity metric options: cosine similarity and dot product and Euclidean distance](../images/similarity-metrics/1785787995936-351285659.png)

*The three metrics covered in this lesson. Each measures closeness in its own way.*

### 4.3 Data flow

A query vector and stored vectors flow into a similarity metric calculation and resulting scores flow into a ranking step that surfaces the most relevant matches.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A query vector gets scored against every stored vector ranked by similarity score and the top-scoring matches get returned as the final result.

![A query vector being scored against every stored vector ranked by similarity score and top-scoring matches being returned](../images/similarity-metrics/1785787997420-396170662.png)

*This scoring and ranking process is exactly how similarity metrics power the actual retrieval step in a RAG system.*

### 5.2 Component interaction

- Similarity metrics operate directly on the embeddings covered throughout this module.
- Vector databases covered in the next module ask you to choose a metric when you create a collection and use it for every search.
- Approximate search indexes covered in the ANN Search Algorithms module are built for one specific metric so the metric choice is fixed at index time.

### 5.3 Scalability considerations

Computing a score against every stored vector is called brute force or exact search. Its cost grows linearly with the number of vectors. Ten thousand vectors are fine. Ten crore vectors are not. Approximate nearest neighbour indexes covered in the ANN Search Algorithms module avoid scoring every vector.

### 5.4 Where it fits in production

Every production vector database asks you to choose a metric. FAISS has IndexFlatIP for inner product and IndexFlatL2 for Euclidean distance. pgvector has the operators  for cosine distance and  for negative inner product and  for Euclidean distance. Qdrant and Pinecone take a metric name such as cosine or dotproduct or euclidean when you create a collection or index.

---

## 6. Examples

### 6.1 Beginner example

Compute all three metrics by hand with NumPy for three small vectors. Vector b points in exactly the same direction as a but is twice as long. Vector c points in a different direction.

```python
import numpy as np

a = np.array([1.0, 2.0, 3.0])
b = np.array([2.0, 4.0, 6.0])
c = np.array([3.0, 2.0, 1.0])

def cosine(x, y):
    return np.dot(x, y) / (np.linalg.norm(x) * np.linalg.norm(y))

def euclidean(x, y):
    return np.linalg.norm(x - y)

print("a vs b  cosine:", round(cosine(a, b), 3), " dot:", np.dot(a, b), " euclidean:", round(euclidean(a, b), 3))
print("a vs c  cosine:", round(cosine(a, c), 3), " dot:", np.dot(a, c), " euclidean:", round(euclidean(a, c), 3))
```

Output:

```text
a vs b  cosine: 1.0  dot: 28.0  euclidean: 3.742
a vs c  cosine: 0.714  dot: 10.0  euclidean: 2.828
```

Cosine says a and b are identical in meaning because they point the same way. Euclidean distance says c is closer to a than b is because the tip of b is far away. Dot product rewards b for being long. The same pair of vectors can look close or far depending on the metric.

### 6.2 Intermediate example

Rank three documents against a query with each metric. Then normalise every vector and rank again.

```python
import numpy as np

query = np.array([1.0, 1.0])
docs = {
    "short on topic doc": np.array([0.9, 1.0]),
    "long mixed doc": np.array([4.0, 1.0]),
    "off topic doc": np.array([-1.0, 0.5]),
}

def rank(score_fn, higher_is_better=True):
    scored = {name: score_fn(query, v) for name, v in docs.items()}
    order = sorted(scored, key=scored.get, reverse=higher_is_better)
    return [(name, round(float(scored[name]), 3)) for name in order]

cosine = lambda x, y: np.dot(x, y) / (np.linalg.norm(x) * np.linalg.norm(y))
dot = lambda x, y: np.dot(x, y)
l2 = lambda x, y: np.linalg.norm(x - y)

print("cosine   :", rank(cosine))
print("dot      :", rank(dot))
print("euclidean:", rank(l2, higher_is_better=False))

normalise = lambda v: v / np.linalg.norm(v)
query = normalise(query)
docs = {name: normalise(v) for name, v in docs.items()}
print("after normalising")
print("cosine   :", rank(cosine))
print("dot      :", rank(dot))
print("euclidean:", rank(l2, higher_is_better=False))
```

Output:

```text
cosine   : [('short on topic doc', 0.999), ('long mixed doc', 0.857), ('off topic doc', -0.316)]
dot      : [('long mixed doc', 5.0), ('short on topic doc', 1.9), ('off topic doc', -0.5)]
euclidean: [('short on topic doc', 0.1), ('off topic doc', 2.062), ('long mixed doc', 3.0)]
after normalising
cosine   : [('short on topic doc', 0.999), ('long mixed doc', 0.857), ('off topic doc', -0.316)]
dot      : [('short on topic doc', 0.999), ('long mixed doc', 0.857), ('off topic doc', -0.316)]
euclidean: [('short on topic doc', 0.053), ('long mixed doc', 0.534), ('off topic doc', 1.622)]
```

Before normalising the three metrics produce three different rankings. Dot product puts the long document first. Euclidean distance even ranks the off topic document above the long one. After normalising all three agree. This is the single most useful thing to remember from this lesson.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> OpenAI documents that its embeddings are normalised to length 1. Cosine similarity and dot product therefore give identical rankings for them and many teams use the faster dot product. Sentence Transformers models store a recommended metric in `similarity_fn_name` and `model.similarity()` uses it automatically.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that ranks documents with a real embedding model. It normalises the embeddings and uses the metric the model itself recommends.

```python
from sentence_transformers import SentenceTransformer

embedder = SentenceTransformer("all-MiniLM-L6-v2")
print(embedder.similarity_fn_name)

query = "How long do refunds take?"
documents = ["Refunds take 5 days.", "Shipping takes 2 days.", "Support hours are 9 to 5."]

query_embedding = embedder.encode(query, normalize_embeddings=True)
document_embeddings = embedder.encode(documents, normalize_embeddings=True)

scores = embedder.similarity(query_embedding, document_embeddings)[0]
ranked = sorted(zip(documents, scores.tolist()), key=lambda x: x[1], reverse=True)

for doc, score in ranked:
    print(f"{score:.3f}: {doc}")
```

### 7.2 Code explanation

- similarity_fn_name shows the metric the model was configured with. For all-MiniLM-L6-v2 it is cosine.
- normalize_embeddings=True scales every vector to length 1 so cosine and dot product give the same ranking.
- embedder.similarity() applies the model's configured metric and returns a matrix with one row per query and one column per document.
- Sorting by score in descending order puts the most relevant document first. The refunds sentence should come out on top.
- The first run downloads the model which is about 90 MB.

### 7.3 Best coding practices

- Use the metric recommended on the embedding model's card. Models trained with cosine loss should be searched with cosine or with dot product on normalised vectors.
- Normalise vectors once at write time if you plan to use dot product as cosine.
- Check whether a score is a similarity or a distance before sorting. Sorting a distance in descending order returns the worst matches first.
- Never mix vectors from two different embedding models in one comparison.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- NumPy for writing any metric yourself in a few lines.
- SciPy whose scipy.spatial.distance.cosine returns cosine distance (1 minus similarity) not similarity.
- scikit-learn with cosine_similarity and euclidean_distances for whole matrices at once.
- Sentence Transformers with model.similarity() and util.cos_sim and util.dot_score.
- FAISS for fast inner product and L2 search over millions of vectors.

### 8.2 Frameworks

Every vector database and RAG framework exposes the metric as a setting. LangChain and LlamaIndex pass it to the underlying store. Chroma uses an hnsw space setting of cosine or ip or l2. Qdrant uses Cosine or Dot or Euclid or Manhattan.

### 8.3 Tools

Retrieval evaluation tools such as the ones in the Evaluation module help check that a chosen metric actually returns the right documents for real questions.

### 8.4 When to use each

| Metric | Use it when | Watch out for |
|---|---|---|
| Cosine similarity | The model card recommends it (most text embedding models) | Slightly more work per pair than a plain dot product |
| Dot product | Vectors are normalised or the model was trained for dot product | On unnormalised vectors long vectors win unfairly |
| Euclidean distance | The model or the downstream method assumes L2 space such as some image models and k means clustering | Lower is better so sort ascending |

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Turns a fuzzy idea of similar meaning into a precise number a computer can sort.
- Simple arithmetic that runs very fast on CPUs and GPUs.
- On normalised vectors all three metrics agree so the choice becomes a speed decision.

### 9.2 Drawbacks

- Exact comparison against every candidate becomes slow as a knowledge base grows very large.
- Using the wrong metric for a model can produce misleading rankings.
- Scores are only comparable within one model. A cosine of 0.6 means very different things for two different models.

### 9.3 Trade-offs

The choice of similarity metric must match what the embedding model actually expects since using the wrong metric can produce misleading rankings even with otherwise good embeddings.

![Metric choice needing to match what the embedding model expects and the wrong metric producing misleading rankings](../images/similarity-metrics/1785787999005-690043515.png)

*This dependency is why the metric must come from the embedding model card.*

### 9.4 Common mistakes

- Using a metric not recommended for the embedding model in use.
- Using a fixed score threshold such as 0.8 copied from another model. Pick thresholds from your own data.
- Sorting a distance in the wrong direction.
- Forgetting that SciPy returns cosine distance and not cosine similarity.

---

## 10. Best Practices

### 10.1 Industry standards

Common practice is to use the metric named on the embedding model's card and to normalise vectors at write time. The same metric must be used when building the index and when searching it.

### 10.2 Optimization techniques

Normalise once and use dot product to get cosine rankings at the lowest cost. At large scale use an approximate index covered in the ANN Search Algorithms module instead of comparing every candidate.

### 10.3 Performance recommendations

Keep a small set of 20 to 50 real questions with known correct documents. Check that the top result is right for most of them after any change of metric or model.

---

## 11. Real Company Usage

### 11.1 OpenAI

OpenAI's embeddings guide recommends cosine similarity and notes that its embeddings are normalised to length 1. That means cosine similarity and dot product give the same ranking.

### 11.2 Meta

Meta's open source FAISS library provides exact and approximate search for both inner product and Euclidean distance. Cosine is done by normalising vectors and using inner product.

### 11.3 Google

Google Cloud Vertex AI Vector Search lets you choose dot product distance or cosine distance or squared L2 distance when you create an index.

### 11.4 Amazon

Amazon OpenSearch Service supports k nearest neighbour search with L2 and cosine and inner product space types.

### 11.5 Microsoft

Azure AI Search lets each vector field use cosine or Euclidean or dot product as its similarity metric.

### 11.6 PostgreSQL with pgvector

The pgvector extension adds the operators  and  and  for cosine distance and negative inner product and Euclidean distance. It is used by many teams that already run Postgres.

### 11.7 Production architecture

A typical production system picks the metric from the embedding model card and normalises vectors when they are written. It builds the index for that metric and uses the same metric for every query.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small ranking tool that scores documents against a query with all three metrics and shows where they disagree.

### 12.2 Step-by-step implementation

- Embed a query and ten short documents with one embedding model.
- Score every document with cosine similarity and dot product and Euclidean distance.
- Print the three rankings side by side and note any differences.
- Normalise all vectors and score again. Confirm that the three rankings now match.
- Check that the most relevant document ranks first.

### 12.3 Production-ready approach

A production ready version normalises embeddings at write time and stores them in a vector database configured with the model's metric. It is checked against a fixed set of evaluation questions.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a mismatch between the metric used to build the index and the metric expected by the model. Another is sorting distances in descending order so the worst matches appear first.

### 13.2 Debugging techniques

If rankings look wrong print the vector lengths. If they vary a lot and you use dot product then normalise. Also compute cosine by hand with NumPy for one query and compare it with the score your database returns.

### 13.3 Monitoring

Track the top score per query over time. A sudden drop in typical scores often means the model or the preprocessing changed. The Evaluation module covers retrieval metrics in depth.

### 13.4 Logging

Log the model name and the metric and the top k scores with each retrieval. This makes it easy to debug and compare runs later.

### 13.5 Security

Ensure similarity computations do not inadvertently expose scores or rankings for content a user should not have access to.

### 13.6 Cost optimization

Dot product on normalised vectors is the cheapest metric. Smaller embedding dimensions from the previous lesson also cut the cost of every comparison.

---

## 14. Summary

### 14.1 Key takeaways

- A similarity metric turns two vectors into one number.
- Cosine similarity measures angle. Dot product measures angle and length. Euclidean distance measures the gap between points.
- On normalised vectors all three give the same ranking.

### 14.2 Important points to remember

- Higher is better for cosine and dot product. Lower is better for Euclidean distance.
- Use the metric on the embedding model's card and keep it the same for indexing and search.
- The next lesson covers embedding fine tuning which adapts a model to your own domain.

### 14.3 Quick revision

Similarity metrics turn two embedding vectors into one score. Cosine similarity uses the angle. Dot product uses angle and length. Euclidean distance uses the straight line gap. Normalise your vectors and all three agree. The next lesson covers embedding fine tuning.

