# Euclidean Distance

*AI Engineer › Statistics & Probability › Geometry* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/euclidean-distance

The Linear Algebra module ended with PCA which squeezes a dataset into fewer directions. This Geometry module now asks a simpler question that almost every AI system needs answered: how far apart are two vectors? Euclidean distance is the first and most familiar answer. It is the straight-line distance between two points and it powers nearest neighbour search k-means clustering and many vector databases.

![Point A and point B measured by the straight line distance between them](../images/euclidean-distance/1785844773483-220665094.png)

*This is exactly what Euclidean distance measures: the plain straight-line distance between two points.*

---

## 1. Introduction

### 1.1 What is it?

Euclidean distance measures the straight-line distance between two vectors by treating each one as a point in space. For two vectors a and b with n values each the formula is d(a b) = square root of ((a1 minus b1) squared plus (a2 minus b2) squared plus ... plus (an minus bn) squared). In 2D this is exactly the Pythagoras theorem you learnt in school. It is also the same thing as the magnitude (L2 norm) of the difference vector a minus b from the magnitude lesson so d(a b) = norm(a minus b).

### 1.2 Why does it exist?

Euclidean distance exists because many questions in machine learning are really closeness questions. Which stored item is nearest to this query? Which cluster centre is this customer closest to? The straight-line distance is the natural ruler for these questions because it treats every direction the same way and it matches our everyday idea of distance in the physical world.

### 1.3 Why should you learn it?

Distance is the starting point of the whole Geometry module. Manhattan distance in the next lesson changes how the differences are added up. Cosine similarity and cosine distance after that ignore length and look only at direction. Knowing exactly what Euclidean distance measures makes it easy to see what each of those alternatives changes and when that change helps.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A Swiggy delivery partner in Bengaluru is 3 km east and 4 km north of a restaurant. A drone flying straight from the restaurant to him covers exactly 5 km because the square root of 3 squared plus 4 squared is 5. Euclidean distance applies this same straight-line idea to vectors that may have 768 values instead of 2.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An online furniture store wants to show similar products. Each product is stored as a vector of length width height and price after scaling. For a sofa a shopper is viewing the store needs the 10 products with the smallest distance to it. Euclidean distance gives a single number per product so the store can sort and pick the top 10. If the features are not scaled first price in rupees would swamp the size measurements in centimetres. Section 9.3 shows that problem in code.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> k nearest neighbours k-means clustering and many vector indexes are defined in terms of a distance. Without a clear idea of what Euclidean distance measures teams pick it or replace it blindly. They then get surprising results such as long documents always looking far away or one large valued feature controlling every result.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Euclidean distance | The straight-line distance between two points or vectors |
| L2 distance | Another common name for Euclidean distance because it is the L2 norm of a minus b |
| Squared Euclidean distance | The sum of squared differences without the final square root; it ranks neighbours in the same order and is cheaper to compute |
| Distance versus similarity | Smaller distance means more similar which is the opposite of a similarity score where larger means more similar |

### 3.2 Fundamental principles

Point A and point B get their straight-line distance measured. A smaller distance means more similar while a larger distance means less similar. Euclidean distance is a true metric which means it follows three rules. The distance is 0 only when the two points are the same. The distance from A to B equals the distance from B to A. Going from A to C directly is never longer than going through B which is called the triangle inequality. Many search indexes depend on these rules to skip points safely.

![Point A and point B having their straight-line distance measured with smaller distance meaning more similar and larger distance meaning less similar](../images/euclidean-distance/1785788280914-226142359.png)

*This straightforward distance measurement is exactly what defines Euclidean distance as a similarity metric.*

### 3.3 Important components

- Two vectors with the same number of values treated as points in space.
- The difference between their corresponding values at each dimension.
- The squaring step which makes every difference positive and punishes large differences much more than small ones.
- The final sum and square root that combine these differences into one overall measure in the same units as the original values.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Take two vectors with the same number of values.
> - Subtract corresponding values and square each resulting difference.
> - Sum all these squared differences together.
> - Take the square root of this sum to get the final Euclidean distance.

### 4.2 Internal processing

Corresponding values get subtracted and squared all squared differences get summed and the square root of that sum produces the final Euclidean distance. For a = (1 2) and b = (4 6) the differences are negative 3 and negative 4. Their squares are 9 and 16 which sum to 25 and the square root of 25 is 5. The squaring step matters: a difference of 10 in one value adds 100 while ten differences of 1 add only 10. So one big gap counts more than many small ones.

![Subtracting corresponding values and squaring each difference summing all squared differences and taking the square root of the sum](../images/euclidean-distance/1785788284039-791005289.png)

*This step-by-step calculation is exactly the classic formula behind Euclidean distance.*

### 4.3 Data flow

Two vectors flow into the distance calculation and a single non negative number flows out with smaller values indicating closer more similar vectors. In a search system one query vector is compared with every stored vector and the stored vectors are sorted by this number from smallest to largest.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Two vectors pointing in the same direction but with different magnitudes appear identical under cosine similarity which only looks at the angle as you saw in the angle between vectors lesson. Under Euclidean distance they can be far apart because distance directly reflects magnitude differences. There is a neat link between the two. Expanding the formula gives norm(a minus b) squared = norm(a) squared plus norm(b) squared minus 2 times dot(a b). When both vectors have length 1 this becomes 2 minus 2 times the cosine similarity so on unit vectors Euclidean distance and cosine similarity rank neighbours in exactly the same order.

![Two vectors with the same direction but different magnitude appearing very similar under cosine similarity but quite different under Euclidean distance](../images/euclidean-distance/1785788282521-748793677.png)

*This exact behavioral difference is why choosing the right metric matched to the specific embedding model matters so much.*

### 5.2 Component interaction

- Manhattan distance in the next lesson keeps the same idea of comparing values position by position but adds absolute differences instead of squared ones.
- Cosine similarity and cosine distance later in this module ignore magnitude and compare only direction.
- Vector databases and approximate nearest neighbour indexes such as FAISS HNSW and ScaNN offer Euclidean (L2) distance as one of their configurable metrics.

### 5.3 Scalability considerations

Computing one Euclidean distance between two d dimensional vectors takes about 3d basic operations which is the same order of cost as a dot product. The real cost comes from comparing a query against millions of stored vectors. Libraries skip the square root because it does not change the ranking and they use the expansion from section 5.1 to turn the work into one large matrix multiplication. For very large collections exact search is replaced by approximate indexes that check only a small part of the data.

### 5.4 Where it fits in production

Production systems use Euclidean distance in k-means clustering in classical k nearest neighbour models on scaled tabular data and in vector search for embeddings that were trained with an L2 objective. Many face recognition and image retrieval models are trained so that the L2 distance between embeddings is meaningful. For normalised text embeddings it gives the same ranking as cosine similarity so either choice works.

---

## 6. Examples

### 6.1 Beginner example

Compute the Euclidean distance between a = (1 2) and b = (4 6) step by step the same way section 4.2 did by hand. Printing each step makes it easy to see where the 5 comes from.

```python
import numpy as np

a = np.array([1, 2])
b = np.array([4, 6])

diff = a - b
print(diff)                         # [-3 -4]
print(diff ** 2)                    # [ 9 16]
print(np.sum(diff ** 2))            # 25
print(np.sqrt(np.sum(diff ** 2)))   # 5.0, the same 3 4 5 triangle as the delivery story
```

### 6.2 Intermediate example

Compare Euclidean distance with cosine similarity for one query and three stored vectors. Then normalise every vector to length 1 and check the identity from section 5.1: the squared distance between unit vectors equals 2 minus 2 times the cosine similarity.

```python
import numpy as np

query = np.array([1.0, 1.0])
docs = {
    "same direction, long": np.array([5.0, 5.0]),
    "nearby, other angle": np.array([1.5, 0.5]),
    "same direction, short": np.array([0.9, 0.9]),
}

def cosine(a, b):
    return np.dot(a, b) / (np.linalg.norm(a) * np.linalg.norm(b))

for name, v in docs.items():
    print(f"{name:22s} euclidean={np.linalg.norm(query - v):.3f} cosine={cosine(query, v):.3f}")

q_unit = query / np.linalg.norm(query)
for name, v in docs.items():
    v_unit = v / np.linalg.norm(v)
    d2 = np.sum((q_unit - v_unit) ** 2)
    print(f"{name:22s} squared distance={d2:.3f} 2 - 2*cosine={2 - 2 * cosine(query, v):.3f}")
# same direction, long   euclidean=5.657 cosine=1.000
# nearby, other angle    euclidean=0.707 cosine=0.894
# same direction, short  euclidean=0.141 cosine=1.000
# same direction, long   squared distance=0.000 2 - 2*cosine=0.000
# nearby, other angle    squared distance=0.211 2 - 2*cosine=0.211
# same direction, short  squared distance=0.000 2 - 2*cosine=0.000
```

The long vector (5 5) points exactly the same way as the query so cosine similarity gives it a perfect 1.0. Euclidean distance puts it last at 5.657 because it is far from the query in absolute terms. After normalising both measures agree because length has been removed.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> FAISS the open source similarity search library from Meta has IndexFlatL2 as its most basic index. It compares a query with every stored vector using squared Euclidean distance. Many teams start with it as an exact baseline and then move to approximate indexes once the collection grows. Section 8.1 shows it running.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example. It checks the input shapes computes the distance three ways and then finds the nearest of several stored points with one vectorised call.

```python
import numpy as np
from scipy.spatial.distance import euclidean, cdist

def euclidean_distance(a, b):
    a = np.asarray(a, dtype=float)
    b = np.asarray(b, dtype=float)
    if a.shape != b.shape:
        raise ValueError(f"shape mismatch: {a.shape} vs {b.shape}")
    return np.sqrt(np.sum((a - b) ** 2))

vector_a = np.array([1.0, 2.0, 3.0])
vector_b = np.array([4.0, 5.0, 6.0])

print("Euclidean distance:", euclidean_distance(vector_a, vector_b))
print("NumPy built-in:", np.linalg.norm(vector_a - vector_b))
print("SciPy:", euclidean(vector_a, vector_b))

points = np.array([[0.0, 0.0, 0.0], [4.0, 5.0, 6.0], [1.0, 2.0, 2.0]])
dists = np.linalg.norm(points - vector_a, axis=1)
print("distances to each point:", np.round(dists, 4))
print("nearest point index:", np.argmin(dists))
print(np.round(cdist([vector_a], points), 4))
# Euclidean distance: 5.196152422706632
# NumPy built-in: 5.196152422706632
# SciPy: 5.196152422706632
# distances to each point: [3.7417 5.1962 1.    ]
# nearest point index: 2
# [[3.7417 5.1962 1.    ]]
```

### 7.2 Code explanation

- euclidean_distance follows the classic formula directly squaring differences summing and taking the square root. It raises an error on mismatched shapes because NumPy broadcasting would otherwise silently compare the wrong values.
- np.linalg.norm and scipy.spatial.distance.euclidean give the same result using well tested library code.
- np.linalg.norm(points - vector_a axis=1) computes the distance to every row at once which is far faster than a Python loop.
- scipy.spatial.distance.cdist returns a full matrix of distances between two sets of points which is handy for small clustering jobs.

### 7.3 Best coding practices

- Remember that Euclidean distance is a distance so lower values mean more similar the opposite of a typical similarity score.
- Scale tabular features before using Euclidean distance so no single large valued column dominates.
- Use squared distance when you only need a ranking since it skips the square root and gives the same order.
- Check whether the embedding model you use was trained for L2 or cosine and whether its outputs are already normalised.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- NumPy (np.linalg.norm) and SciPy (scipy.spatial.distance.euclidean and cdist) for direct calculations.
- scikit-learn where KNeighborsClassifier uses the Minkowski metric with p = 2 by default which is Euclidean distance and KMeans assigns points to the nearest centre by Euclidean distance.
- FAISS with IndexFlatL2 for exact search and IVF or HNSW indexes for approximate search with the L2 metric.

```python
import numpy as np
import faiss

rng = np.random.default_rng(42)
vectors = rng.random((1000, 64)).astype("float32")
query = vectors[:1] + 0.01

index = faiss.IndexFlatL2(64)
index.add(vectors)
distances, ids = index.search(query, 3)
print(ids)
print(np.round(distances, 4))
print(np.round(np.sum((vectors[ids[0][0]] - query[0]) ** 2), 4))
# [[  0 612 331]]
# [[0.0064 4.8483 6.0761]]
# 0.0064
```

The query is the first stored vector shifted by 0.01 in each of 64 values so its nearest neighbour is vector 0. The returned distance 0.0064 is 64 times 0.01 squared. FAISS reports squared distances so take a square root if you need the real distance.

### 8.2 Frameworks

Most vector databases support Euclidean distance alongside cosine and dot product. Pinecone calls it euclidean. Milvus and Chroma call it L2 and Chroma uses it as the default. pgvector for PostgreSQL uses the  operator for L2 distance. Several of these return the squared value so read the documentation before comparing scores across systems.

### 8.3 Tools

Plot a small set of 2D points with matplotlib and draw circles of equal Euclidean distance around a query. Every point on one circle is equally close which shows that Euclidean distance treats all directions the same. For real embeddings reduce them to 2D with PCA from the previous module before plotting.

### 8.4 When to use each

Use Euclidean distance for scaled numeric features low dimensional data clustering with k-means and embeddings trained with an L2 loss. For text embeddings follow the model card. Most recommend cosine similarity and if the vectors are normalised Euclidean distance gives the same ranking anyway.

![Text embeddings usually preferring cosine similarity or dot product and some image or numeric embeddings sometimes preferring Euclidean distance](../images/euclidean-distance/1785788285664-608727089.png)

*This general guideline is exactly what helps decide when Euclidean distance is actually the right metric to reach for.*

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Provides an intuitive geometric measure of similarity as straight-line distance.
- Is a true metric so it obeys the triangle inequality which many search structures rely on.
- Well suited for data where magnitude carries meaningful information.
- Easy to compute and supported by every numeric and vector search library.

### 9.2 Drawbacks

- Very sensitive to feature scale so unscaled columns with large values dominate the result.
- Squaring makes it sensitive to outliers where one large difference outweighs many small ones.
- In very high dimensions distances between random points become similar to each other which the curse of dimensionality lesson later in this module explains.
- Treats magnitude differences as real differences even for text embeddings where length often carries little meaning.

### 9.3 Trade-offs

Euclidean distance captures magnitude differences that cosine similarity ignores. That is a benefit when magnitude means something and a drawback when it does not. Feature scale is the other big trade off. The code below compares four customers by age and annual income in rupees. On raw values the 58 year old looks closest to the 25 year old because their incomes are close and age differences are tiny next to rupee differences. After standardising each column the 27 year old with a similar income is clearly closest.

```python
import numpy as np

people = np.array([
    [25, 600000],   # person 0: age 25 earning 6 lakh
    [27, 640000],   # person 1: age 27 earning 6.4 lakh
    [58, 610000],   # person 2: age 58 earning 6.1 lakh
    [40, 1500000],  # person 3: age 40 earning 15 lakh
], dtype=float)

raw = np.linalg.norm(people - people[0], axis=1)
print(np.round(raw, 1))

scaled = (people - people.mean(axis=0)) / people.std(axis=0)
std_d = np.linalg.norm(scaled - scaled[0], axis=1)
print(np.round(std_d, 3))
# [     0.   40000.   10000.1 900000. ]
# [0.    0.184 2.507 2.613]
```

### 9.4 Common mistakes

- Using raw unscaled features so the column with the biggest numbers decides every result.
- Forgetting that Euclidean distance is a distance not a similarity score so smaller values indicate closer matches.
- Comparing a squared distance from one library with a plain distance from another.
- Comparing vectors from two different embedding models whose spaces are unrelated.

---

## 10. Best Practices

### 10.1 Industry standards

Standard practice is to scale tabular features (for example with scikit-learn StandardScaler) before any Euclidean based model and to use the metric an embedding model was trained with. For k-means Euclidean distance is part of the algorithm itself because each centre is the mean of its points.

### 10.2 Optimization techniques

Skip the square root when only the ranking matters. Precompute the squared norm of every stored vector once so each new query needs only one dot product per vector using the expansion from section 5.1. Store vectors as float32 rather than float64 to halve memory and speed up search.

### 10.3 Performance recommendations

Measure recall and speed on a sample of real queries before choosing between exact search and an approximate index. Exact IndexFlatL2 style search is fine for tens of thousands of vectors. Beyond that an approximate index usually gives near identical results much faster.

---

## 11. Real Company Usage

### 11.1 Google

Vertex AI Vector Search lets you choose SQUARED_L2_DISTANCE as the distance measure for an index alongside dot product and cosine options. Google's open source ScaNN library also supports squared L2 distance.

### 11.2 OpenAI

OpenAI documents that its embeddings are normalised to length 1. Because of the identity in section 5.1 cosine similarity and Euclidean distance then give identical rankings so the choice of metric does not change search results.

### 11.3 Meta

Meta's FAISS library uses squared L2 distance in IndexFlatL2 and in many of its approximate indexes. Section 8.1 shows it in code.

### 11.4 PostgreSQL pgvector and Chroma

The pgvector extension for PostgreSQL provides the  operator for L2 distance and Chroma uses L2 as its default distance for a collection.

### 11.5 Amazon

The k-NN feature of Amazon OpenSearch Service supports an l2 space type for vector fields alongside cosine and inner product.

### 11.6 Microsoft

Azure AI Search lets you set the vector search metric to euclidean alongside cosine and dotProduct.

### 11.7 Production architecture

A typical production system stores embeddings in a vector database with a metric chosen to match the embedding model. Each query is embedded with the same model and the database returns the nearest vectors by that metric. If a team switches models it re-embeds all stored vectors and checks the metric again.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compare Euclidean distance and cosine similarity rankings on the same set of vectors with varying magnitudes then show that normalising removes the difference.

### 12.2 Step-by-step implementation

1. Create a set of vectors with similar directions but noticeably different magnitudes.
2. Rank them by Euclidean distance against a query vector.
3. Rank the same vectors by cosine similarity against the same query.
4. Normalise every vector to length 1 and rank by Euclidean distance again.
5. Compare the three rankings and explain where and why they differ.

```python
import numpy as np

query = np.array([1.0, 1.0])
vectors = np.array([
    [4.0, 4.4],    # 0: almost the same direction but far away
    [1.5, 0.5],    # 1: close by but at a different angle
    [0.8, 1.0],    # 2: close by and almost the same direction
    [-1.0, -1.0],  # 3: opposite direction
    [3.0, 0.0],    # 4: along the x axis
])

euclid = np.linalg.norm(vectors - query, axis=1)
cos = vectors @ query / (np.linalg.norm(vectors, axis=1) * np.linalg.norm(query))
print("euclidean:", np.round(euclid, 3))
print("cosine:   ", np.round(cos, 3))
print("euclidean ranking:", np.argsort(euclid))   # smallest distance first
print("cosine ranking:   ", np.argsort(-cos))     # largest similarity first

unit = vectors / np.linalg.norm(vectors, axis=1, keepdims=True)
q_unit = query / np.linalg.norm(query)
print("euclidean ranking on unit vectors:", np.argsort(np.linalg.norm(unit - q_unit, axis=1)))
# euclidean: [4.534 0.707 0.2   2.828 2.236]
# cosine:    [ 0.999  0.894  0.994 -1.     0.707]
# euclidean ranking: [2 1 4 3 0]
# cosine ranking:    [0 2 1 4 3]
# euclidean ranking on unit vectors: [0 2 1 4 3]
```

Vector 0 points almost exactly like the query so cosine ranks it first while Euclidean distance ranks it last because it is far away. Vector 3 points the opposite way yet Euclidean distance places it ahead of vector 0 since it is closer in absolute terms. Once every vector has length 1 the Euclidean ranking matches the cosine ranking exactly.

### 12.3 Production-ready approach

A production-ready version scales tabular features with a fitted scaler that is reused at query time. It picks the metric the embedding model was trained with and normalises vectors once at write time if cosine style behaviour is wanted. It also tests the chosen setup on a labelled sample of queries before launch.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

The most common bugs are sorting distances in descending order as if they were similarity scores and forgetting to apply the same scaler to queries that was applied to the stored data. Another is mixing squared and plain distances when setting a threshold.

### 13.2 Debugging techniques

Check a pair by hand: the distance of a vector to itself must be 0 and the distance from A to B must equal B to A. If the nearest results look random print the per feature differences for one pair to see which column dominates.

### 13.3 Monitoring

Track the distance to the top result over time. A steady rise usually means incoming queries have drifted away from the stored data or a model or scaler changed without the stored vectors being updated.

### 13.4 Logging

Log the metric name whether distances are squared the embedding model version and the top distances for each retrieval request. That makes it possible to explain why a result was returned weeks later.

### 13.5 Security

Embeddings can leak information about the text or images they came from so restrict who can read raw vectors. Validate the length of incoming query vectors since a vector of the wrong size should be rejected rather than silently broadcast.

### 13.6 Cost optimization

Use float32 vectors squared distances and precomputed norms. Reduce dimensions with PCA when tests show little loss in quality since cost grows with the number of values per vector.

---

## 14. Summary

### 14.1 Key takeaways

- Euclidean distance is the square root of the sum of squared differences which is norm(a minus b).
- Smaller distances mean more similar vectors the opposite relationship from a similarity score.
- It is sensitive to feature scale and outliers so scale features first.
- On unit length vectors squared Euclidean distance equals 2 minus 2 times cosine similarity so both give the same ranking.

### 14.2 Important points to remember

- Squared distance gives the same ranking and is cheaper so many libraries return it.
- k-means and default k nearest neighbours in scikit-learn use Euclidean distance.
- The next lesson covers Manhattan distance which adds absolute differences instead of squared ones.

### 14.3 Quick revision

Euclidean distance measures the straight-line distance between two vectors with smaller distances meaning more similar vectors. It reflects magnitude and feature scale so scale features first and remember that on normalised vectors it ranks exactly like cosine similarity. The next lesson covers Manhattan distance which measures distance along a grid instead of in a straight line.

