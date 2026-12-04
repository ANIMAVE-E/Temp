# Cosine Similarity

*AI Engineer › Statistics & Probability › Geometry* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/cosine-similarity

The last two lessons measured how far apart two vectors are with Euclidean and Manhattan distance. Both of them grow when a vector simply gets longer. Cosine similarity asks a different question: do the two vectors point the same way? It is the most widely used way to compare text embeddings in semantic search and RAG systems and it builds directly on the dot product and angle between vectors lessons from the Linear Algebra module.

![Vector A and vector B with the angle between them measured ignoring magnitude](../images/cosine-similarity/1785844770280-648505285.png)

*This is exactly what cosine similarity measures: the angle between two vectors regardless of how long they are.*

---

## 1. Introduction

### 1.1 What is it?

Cosine similarity is the cosine of the angle between two vectors. It is computed as cos(a b) = dot(a b) / (norm(a) times norm(b)). The score is 1 when the vectors point the same way 0 when they are orthogonal and negative 1 when they point in opposite directions. Because the dot product is divided by both lengths making a vector 10 times longer does not change the score at all. It is undefined for the zero vector since that would mean dividing by 0.

### 1.2 Why does it exist?

Cosine similarity exists because for many kinds of data the direction of a vector carries the meaning and the length mostly carries noise or size. A long news report and a short one about the same cricket match use the same words in similar proportions. Their word count vectors point the same way even though one is much longer. Embedding models are usually trained so that texts with similar meaning point in similar directions which makes the angle the natural thing to compare.

### 1.3 Why should you learn it?

Cosine similarity is the default metric suggested by most text embedding model cards and the default in many vector databases. Knowing exactly what it measures explains why a score of 0.8 may be good for one model and poor for another and why normalising vectors lets you swap it for a plain dot product. The next lesson turns it into cosine distance for tools that expect a distance.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Two people at Mumbai CST point towards the Gateway of India. One has a longer arm than the other but both give exactly the same useful information: the direction. Cosine similarity captures this same idea. It cares about the direction a vector points and not how long it is.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A news app wants to show related articles. It represents every article as a vector of word counts. A 2000 word match report and a 200 word summary of the same match end up with very different vector lengths. Under Euclidean distance the summary looks closer to a short recipe article than to the long report. Cosine similarity compares only the proportions of words so the two match articles score as equally related. Section 6.2 shows this in code.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a length independent measure search results get skewed by factors unrelated to meaning such as how long a document is or how many times a word repeats. Cosine similarity removes that effect in one step by dividing out both lengths.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Cosine similarity | dot(a b) divided by norm(a) times norm(b) which is the cosine of the angle between the vectors |
| Angle | The geometric measure of direction difference between two vectors |
| Magnitude | The length (L2 norm) of a vector which cosine similarity deliberately divides out |
| Normalised vector | A vector divided by its own length so its length is 1; for such vectors cosine similarity equals the dot product |

### 3.2 Fundamental principles

Vector A and vector B get their angle measured. A small angle means high similarity while a large angle means low similarity. An angle of 0 degrees gives 1. An angle of 60 degrees gives 0.5. An angle of 90 degrees gives 0 and 180 degrees gives negative 1. For vectors with no negative values such as word counts or TF-IDF the score can never go below 0 so it ranges from 0 to 1.

![Vector A and vector B having their angle measured with a small angle meaning high similarity and a large angle meaning low similarity](../images/cosine-similarity/1785788087467-402287907.png)

*This angle-based measurement is exactly what defines cosine similarity as a metric.*

### 3.3 Important components

- Two vectors of the same length (number of values) being compared.
- Their dot product which measures how much they overlap.
- Their two magnitudes which are divided out so length stops mattering.
- The resulting score between negative 1 and 1 indicating how aligned the two vectors are.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take two vectors of the same dimension to compare.
> - Compute their dot product.
> - Compute the magnitude of each vector.
> - Divide the dot product by the product of the two magnitudes. The result is the cosine of the angle directly and there is no need to work out the angle itself.
> - Use this score to rank candidates with higher scores first.

### 4.2 Internal processing

Two vectors pointing in the same direction produce a cosine similarity of 1 regardless of their length. This is easy to prove. If b is 3 times a then dot(a b) is 3 times norm(a) squared and norm(b) is 3 times norm(a) so the 3s cancel. For a = (1 2 3) and b = (4 5 6) the dot product is 32 and the lengths are 3.7417 and 8.775 which gives 0.9746 or an angle of about 12.9 degrees.

![Two vectors pointing the same direction producing high cosine similarity regardless of length with length differences not affecting the score](../images/cosine-similarity/1785788088961-310065704.png)

*This deliberate disregard for length is exactly what makes cosine similarity so robust for comparing embeddings of varying text lengths.*

### 4.3 Data flow

Two vectors flow into the calculation and a single score flows out. In a search system the query vector is compared with every stored vector and results are sorted from the highest score to the lowest. If all stored vectors are normalised once when they are saved each comparison becomes a single dot product.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A score near 1 means very similar direction. A score near 0 means unrelated direction. A score near negative 1 means opposite direction. In practice most text embedding models never use the whole range. Their vectors sit in a narrow cone so even unrelated texts often score 0.2 or higher and in some models much higher. Always judge a score against other scores from the same model rather than against the ideal value of 0.

![A score near 1 meaning very similar direction near 0 meaning unrelated and near negative 1 meaning opposite direction](../images/cosine-similarity/1785788090401-938668114.png)

*This clear bounded scoring range is exactly what makes cosine similarity so easy to interpret and use consistently.*

### 5.2 Component interaction

- Cosine similarity is the dot product from the Linear Algebra module divided by both lengths.
- Cosine distance in the next lesson is simply 1 minus cosine similarity for tools that expect a distance.
- On normalised vectors squared Euclidean distance equals 2 minus 2 times cosine similarity so the two give the same ranking as shown in the Euclidean distance lesson.
- Vector databases offer cosine as a configurable metric and many index it by normalising vectors and using an inner product search internally.

### 5.3 Scalability considerations

Computing cosine similarity costs a dot product plus two lengths. At scale the lengths are computed once by normalising every stored vector at ingestion. The query is normalised once and then scoring a million vectors is one matrix vector multiplication. Approximate indexes such as HNSW use the same trick so cosine search is as fast as inner product search.

### 5.4 Where it fits in production

Cosine similarity is the usual metric for text embeddings in semantic search RAG retrieval duplicate question detection and clustering of documents. It is also common for TF-IDF vectors in classical search. Where magnitude carries meaning such as some recommendation models trained with a dot product objective the raw dot product is used instead.

---

## 6. Examples

### 6.1 Beginner example

Compute cosine similarity between a = (1 2 3) and b = (4 5 6) step by step and turn the score back into an angle to see what it means.

```python
import numpy as np

a = np.array([1.0, 2.0, 3.0])
b = np.array([4.0, 5.0, 6.0])

dot = np.dot(a, b)
norm_a = np.linalg.norm(a)
norm_b = np.linalg.norm(b)
cos = dot / (norm_a * norm_b)

print(dot)                                   # 32.0
print(round(norm_a, 4), round(norm_b, 4))    # 3.7417 8.775
print(round(cos, 4))                         # 0.9746
print(round(np.degrees(np.arccos(cos)), 2))  # 12.93 degrees between them
```

### 6.2 Intermediate example

Rank three tiny word count documents against the query cricket score with both cosine similarity and Euclidean distance. The long report uses exactly the same words as the short one five times over.

```python
import numpy as np

vocab = ["cricket", "match", "score", "recipe", "paneer"]
query = np.array([1, 0, 1, 0, 0])            # "cricket score"
docs = {
    "short cricket report": np.array([1, 1, 1, 0, 0]),
    "long cricket report":  np.array([5, 5, 5, 0, 0]),   # same words, 5 times as long
    "paneer recipe":        np.array([0, 0, 0, 3, 2]),
}

def cosine(a, b):
    return np.dot(a, b) / (np.linalg.norm(a) * np.linalg.norm(b))

for name, d in docs.items():
    print(f"{name:21s} cosine={cosine(query, d):.3f} euclidean={np.linalg.norm(query - d):.3f}")
# short cricket report  cosine=0.816 euclidean=1.000
# long cricket report   cosine=0.816 euclidean=7.550
# paneer recipe         cosine=0.000 euclidean=3.873
```

Cosine similarity gives both cricket reports the same 0.816 and gives the recipe 0 because it shares no words with the query. Euclidean distance ranks the recipe ahead of the long cricket report only because the long report has bigger counts. This is the length problem cosine similarity was designed to remove.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The Sentence Transformers library uses cosine similarity as the default for model.similarity and its util.semantic_search helper. A typical FAQ bot embeds every stored question once. It then embeds each user question and returns the stored answers with the highest cosine scores. A threshold tuned on real examples decides when no stored answer is close enough.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example. It guards against the zero vector computes the score by hand and checks it against scikit-learn and Sentence Transformers. It ends by showing that the dot product of normalised vectors gives the same answer.

```python
import numpy as np
import torch
from sklearn.metrics.pairwise import cosine_similarity
from sentence_transformers import util

def manual_cosine_similarity(a, b, eps=1e-12):
    a = np.asarray(a, dtype=float)
    b = np.asarray(b, dtype=float)
    denom = np.linalg.norm(a) * np.linalg.norm(b)
    if denom < eps:
        raise ValueError("cosine similarity is undefined for a zero vector")
    return float(np.dot(a, b) / denom)

vector_a = np.array([1.0, 2.0, 3.0])
vector_b = np.array([2.0, 4.0, 6.0])
vector_c = np.array([-3.0, 0.0, 1.0])

print("Manual a vs b:", manual_cosine_similarity(vector_a, vector_b))
print("Manual a vs c:", manual_cosine_similarity(vector_a, vector_c))
print("scikit-learn:", cosine_similarity([vector_a], [vector_b, vector_c]))
print("Sentence Transformers:", util.cos_sim(torch.tensor(vector_a), torch.tensor(vector_b)).item())

unit_a = vector_a / np.linalg.norm(vector_a)
unit_b = vector_b / np.linalg.norm(vector_b)
print("Dot product of unit vectors:", np.dot(unit_a, unit_b))
# Manual a vs b: 1.0
# Manual a vs c: 0.0
# scikit-learn: [[1. 0.]]
# Sentence Transformers: 1.0
# Dot product of unit vectors: 1.0
```

### 7.2 Code explanation

- manual_cosine_similarity divides the dot product by the product of the vectors' magnitudes and raises a clear error for a zero vector instead of returning nan.
- vector_b is exactly double vector_a in length but points in the same direction so the score is 1.0.
- vector_c has a dot product of 0 with vector_a (negative 3 plus 0 plus 3) so they are orthogonal and the score is 0.0.
- scikit-learn cosine_similarity takes two 2D arrays and returns every pairwise score which is handy for small batches.
- After normalising both vectors a plain dot product gives the same 1.0 which is the trick vector databases use.

### 7.3 Best coding practices

- Use a well-tested library implementation for batches and keep a manual version only for checks.
- Normalise stored vectors once at ingestion and use a dot product at query time.
- Handle zero vectors such as embeddings of empty strings before they produce nan scores.
- Never compare scores from two different embedding models since their score ranges differ.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Sentence Transformers with util.cos_sim and model.similarity which use cosine by default.
- scikit-learn with sklearn.metrics.pairwise.cosine_similarity and sklearn.preprocessing.normalize.
- FAISS where cosine search is done by normalising vectors with faiss.normalize_L2 and using an inner product index such as IndexFlatIP.
- Vector databases such as Pinecone Chroma Weaviate and Qdrant which all offer cosine as a metric.

### 8.2 Frameworks

LangChain and LlamaIndex vector stores pass the metric through to the underlying database and most default to cosine or an equivalent normalised inner product. pgvector for PostgreSQL provides the  operator which returns cosine distance which is 1 minus cosine similarity.

### 8.3 Tools

np.linalg.norm and sklearn.preprocessing.normalize normalise vectors in bulk. A histogram of cosine scores between random pairs from your own data shows the baseline score for your model which is the best guide for setting thresholds.

### 8.4 When to use each

Use cosine similarity for text embeddings unless the model card says otherwise and for TF-IDF or word count vectors where document length should not matter. Use the dot product when the model was trained for it and magnitude carries meaning. Use Euclidean distance for scaled numeric features and clustering with k-means.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Unaffected by vector length so long and short inputs with the same proportions match.
- Bounded between negative 1 and 1 which makes scores easy to read.
- Becomes a plain dot product after normalisation so it is fast at scale.
- Widely supported across embedding models and vector databases.

### 9.2 Drawbacks

- Ignores magnitude even when it carries useful information such as popularity or confidence.
- Undefined for the zero vector.
- Score ranges differ between models so a fixed threshold does not transfer.
- 1 minus cosine similarity does not satisfy the triangle inequality so it is not a true distance metric which the next lesson discusses.

### 9.3 Trade-offs

The main trade off is length invariance against lost information. Dropping magnitude fixes the long document problem but also throws away anything the length encodes. Many modern embedding models already output vectors of length 1 and for those cosine similarity dot product and Euclidean distance all give the same ranking. The choice then only changes the numbers you see and not which results come first.

![Most sentence embedding models recommending cosine similarity making it the default choice for most RAG systems](../images/cosine-similarity/1785788092034-913267653.png)

*This widespread recommendation is exactly why cosine similarity has become the standard go-to metric across the field.*

### 9.4 Common mistakes

- Using a different metric than the embedding model was trained for.
- Setting a single similarity threshold such as 0.5 and reusing it across different models.
- Forgetting to normalise when a database uses inner product search to imitate cosine.
- Feeding zero vectors from empty text into the calculation and getting nan scores.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice is to follow the embedding model card. Most general text embedding models recommend cosine similarity and many ship vectors already normalised to length 1.

### 10.2 Optimization techniques

Normalise all stored vectors once at ingestion and normalise each query once. Each comparison is then a single dot product and a batch of comparisons is one matrix multiplication. Store vectors as float32 to halve memory.

### 10.3 Performance recommendations

Tune any similarity threshold on labelled pairs from your own data. Measure recall at k on sample queries before and after switching models since score ranges and the best threshold both change.

---

## 11. Real Company Usage

### 11.1 Google

The Gemini and Vertex AI embedding documentation uses cosine similarity to compare embeddings and Vertex AI Vector Search offers COSINE_DISTANCE as an index distance measure.

### 11.2 OpenAI

OpenAI recommends cosine similarity for its embedding models and notes that the embeddings are normalised to length 1. That means a plain dot product gives the same result and is faster.

### 11.3 Meta

The FAISS library from Meta documents cosine search as normalising vectors with normalize_L2 and then searching an inner product index.

### 11.4 PostgreSQL pgvector and Chroma

pgvector provides the  operator for cosine distance and Chroma lets a collection use cosine as its distance by setting the space to cosine.

### 11.5 Amazon

The k-NN feature of Amazon OpenSearch Service supports a cosinesimil space type for vector fields.

### 11.6 Microsoft

Azure AI Search supports cosine as a vector search metric alongside euclidean and dotProduct.

### 11.7 Production architecture

A typical production system embeds documents once normalises the vectors and stores them in an index configured for cosine or inner product. Each query is embedded with the same model and normalised. The index returns the top k by score and a threshold tuned on real data filters out weak matches before they reach the user or the LLM.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Build a small top k ranking tool that normalises stored vectors once scores a query with one matrix multiplication and verify that it ignores differences in vector magnitude.

### 12.2 Step-by-step implementation

1. Create a stored matrix with one vector a scaled copy of it a vector in a different direction and the opposite of the first.
2. Normalise every row once as a real system would at ingestion.
3. Normalise the query and score all rows with one matrix vector product.
4. Sort by score and confirm the scaled copy ties with the original while the opposite vector scores negative 1.

```python
import numpy as np

def normalize_rows(m):
    norms = np.linalg.norm(m, axis=1, keepdims=True)
    return m / np.clip(norms, 1e-12, None)

def top_k(query, matrix, k=3):
    unit_matrix = normalize_rows(matrix)            # done once at ingestion in a real system
    unit_query = query / np.linalg.norm(query)
    scores = unit_matrix @ unit_query               # one dot product per stored vector
    order = np.argsort(-scores, kind="stable")[:k]
    return order, scores[order]

stored = np.array([
    [1.0, 2.0, 0.5],
    [10.0, 20.0, 5.0],    # row 0 scaled by 10
    [0.2, 0.1, 3.0],
    [-1.0, -2.0, -0.5],   # row 0 pointing the other way
])
query = np.array([2.0, 4.0, 1.0])

ids, scores = top_k(query, stored, k=4)
print(ids)
print(np.round(scores, 3))
# [0 1 2 3]
# [ 1.     1.     0.276 -1.   ]
```

Rows 0 and 1 both score 1.0 even though row 1 is 10 times longer which proves the magnitude has no effect. Row 3 points the opposite way and scores negative 1. The np.clip call protects against dividing by zero if a stored vector is all zeros.

### 12.3 Production-ready approach

A production-ready approach uses the metric the embedding model recommends normalises vectors once at write time and uses an inner product or cosine index. It stores the model name with every vector so a model change triggers re-embedding and it tunes thresholds on labelled examples.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs include using an inner product index without normalising the vectors so long vectors win unfairly and nan scores from zero vectors produced by empty or whitespace only text. Mixing query and document embeddings from two different models is another frequent cause of poor results.

### 13.2 Debugging techniques

Check that the score of a vector with itself is 1 and that the norms of stored vectors are 1 if you expect them to be normalised. Print the scores of the top 10 results. If they are all nearly equal the embeddings or the threshold need attention.

### 13.3 Monitoring

Track the top 1 score for every query over time. A sudden drop or rise usually means the model the normalisation step or the incoming data changed.

### 13.4 Logging

Log the model name the metric whether vectors were normalised and the top scores for each retrieval request so issues can be traced later.

### 13.5 Security

Treat stored embeddings as sensitive data because text can sometimes be partly reconstructed from them. Validate the dimension of every incoming query vector and reject vectors that are all zeros.

### 13.6 Cost optimization

Normalising once at ingestion rather than at every query reduces the ongoing compute cost. Lower dimensional embedding models or float16 and int8 quantised vectors reduce memory further when tests show the quality loss is acceptable.

---

## 14. Summary

### 14.1 Key takeaways

- Cosine similarity is dot(a b) divided by norm(a) times norm(b) which is the cosine of the angle between the vectors.
- It ranges from negative 1 to 1 and from 0 to 1 for non negative data such as word counts.
- It ignores length so long and short inputs with the same proportions get the same score.
- On normalised vectors it equals the dot product and ranks exactly like Euclidean distance.

### 14.2 Important points to remember

- Normalise once at ingestion and use a dot product at query time.
- Score ranges differ between models so tune thresholds per model.
- The next lesson covers cosine distance which is 1 minus cosine similarity.

### 14.3 Quick revision

Cosine similarity measures the angle between two vectors through dot(a b) / (norm(a) times norm(b)). It gives 1 for the same direction 0 for orthogonal vectors and negative 1 for opposite ones regardless of vector length which makes it the default way to compare text embeddings. The next lesson covers cosine distance which turns this score into a distance by subtracting it from 1.

