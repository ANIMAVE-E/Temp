# Dot Product

*AI Engineer › Statistics & Probability › Linear Algebra* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/dot-product

The previous lesson showed how to add and subtract vectors. This lesson covers the **dot product** which is the most important way to multiply two vectors in AI. It takes two vectors and returns one plain number. That one number sits behind the weighted sum inside every neuron. It also sits behind every attention score in a transformer and every similarity search over embeddings. Unlike cosine similarity which you will meet in the Geometry module the dot product is sensitive to both the direction and the length of the vectors.

![Vector A and vector B multiplied element by element and summed sensitive to both direction and magnitude](../images/dot-product/1785844771861-398722804.png)

*This is exactly what the dot product measures: a similarity score that accounts for both direction and magnitude.*

---

## 1. Introduction

### 1.1 What is it?

The dot product of two vectors a and b of the same length multiplies the numbers in matching positions and adds up the results. For a = (a1 a2 a3) and b = (b1 b2 b3) it is a · b = a1×b1 + a2×b2 + a3×b3. The answer is always a single scalar not a vector. That is why it is also called the scalar product or in more general maths the inner product.

### 1.2 Why does it exist?

It exists because it answers a useful question with very little work: how much do two vectors point the same way? Geometrically a · b = ||a|| × ||b|| × cos(θ) where θ is the angle between the two arrows. So the result grows when the vectors are long and when they point in similar directions. It is zero when they are at a right angle and negative when they point away from each other. The Angle Between Vectors lesson two lessons from now uses this formula to find θ.

### 1.3 Why should you learn it?

Almost every AI computation you will write uses dot products. A neuron computes w · x + b. A transformer compares a query vector with a key vector using q · k. Matrix multiplication which comes later in this module is just a grid of dot products. Vector databases rank documents by the dot product or by cosine similarity which is a dot product of unit vectors. Understanding this one operation makes all of those feel familiar.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> You buy 2 kg rice at ₹60 per kg and 1 litre oil at ₹150 and 3 packets of biscuits at ₹10 each at the kirana shop. Write the quantities as a vector (2 1 3) and the prices as a vector (60 150 10). The shopkeeper multiplies each quantity by its price and adds them: 2×60 + 1×150 + 3×10 = ₹300. That bill is exactly the dot product of the two vectors.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A video app stores each user as a vector of tastes such as how much they like cricket and comedy and drama. Each video gets a vector with the same three features. The score for showing a video to a user is the dot product of the two vectors. A user who loves cricket gets a high score for a cricket highlights video and a low or negative score for a slow drama. The app needs one cheap operation it can run millions of times a second and the dot product is that operation.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without the dot product there is no simple way to turn two lists of numbers into one score that says how well they match. You would also misread scores in practice. A large dot product can mean the vectors point the same way or simply that one of them is very long. Knowing the formula ||a|| × ||b|| × cos(θ) tells you which part is driving the number.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Dot product | The sum of the products of matching vector positions written a · b |
| Scalar result | The dot product always returns one number not a vector |
| Magnitude sensitivity | Doubling the length of either vector doubles the dot product |
| Orthogonal vectors | Vectors at a right angle to each other whose dot product is exactly 0 |
| Normalised vector | A vector scaled to have a length of exactly 1 as in the Unit Vector lesson |
| Inner product | The general maths name for the dot product used in names like IndexFlatIP |

### 3.2 Fundamental principles

Take vector A = (1 2 3) and vector B = (4 5 6). Multiply the matching positions and add them: 1×4 + 2×5 + 3×6 = 4 + 10 + 18 = 32. The sign of the answer is the first thing to read. A positive result means the vectors broadly point the same way. Zero means they are perpendicular. A negative result means they point in broadly opposite directions.

![Vector A and vector B having matching positions multiplied and summed resulting in 32](../images/dot-product/1785788182287-680932002.png)

*This multiply-and-sum operation is exactly what defines the dot product a simple but powerful calculation.*

### 3.3 Important components

- Two vectors with the same number of components. A 3 number vector cannot be dotted with a 4 number vector.
- The multiplication of each matching pair of positions.
- The final sum which is one scalar that reflects both direction and magnitude.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Check that both vectors have the same number of components.
> - Multiply each corresponding pair of values together.
> - Sum all these individual products into one final number.
> - Read the sign and size of that number or divide it by both magnitudes to get the cosine of the angle between them.

### 4.2 Internal processing

A few properties follow straight from the definition. The order does not matter so a · b = b · a. It spreads over addition so a · (b + c) = a · b + a · c. Scaling one vector by a number k scales the result by k. And a vector dotted with itself gives its squared length: v · v = ||v||² which is the shortcut you saw in the Magnitude (Norm) lesson. That last property is why two vectors pointing the same way but with different lengths give different dot products while the cosine of the angle between them stays the same.

![Same direction different magnitude vectors producing identical cosine similarity but different dot product scores](../images/dot-product/1785788183892-394165903.png)

*Same direction and different lengths: the cosine stays the same while the dot product grows with length.*

### 4.3 Data flow

In code two vectors of shape `(d,)` go in and a single number comes out. NumPy writes it as `np.dot(a, b)` or `a @ b`. When one side is a matrix of many vectors such as a matrix of document embeddings with shape `(n, d)` then `docs @ query` returns n dot products at once which is how search over many documents is done in one step.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Normalising both vectors to length 1 before computing their dot product removes the lengths from ||a|| × ||b|| × cos(θ) and leaves just cos(θ). That value is called cosine similarity and the Geometry module covers it in detail. This is the deep connection between the two measures: cosine similarity is simply the dot product of unit vectors.

![Normalizing both vectors to length 1 computing their dot product and the result equaling cosine similarity](../images/dot-product/1785788185401-781635643.png)

*This equivalence is why many systems normalise vectors once and then use the plain dot product as a fast way to get cosine similarity.*

### 5.2 Component interaction

- Magnitude (Norm) from earlier in this module is the square root of a vector dotted with itself.
- The Angle Between Vectors lesson uses the dot product to find the angle between two vectors.
- Matrix Multiplication later in this module computes one dot product for every row and column pair.
- Projection later in this module uses the dot product to find how much of one vector lies along another.
- Cosine similarity and Euclidean distance in the Geometry module are both built from dot products.

### 5.3 Scalability considerations

For two vectors with d numbers the dot product costs d multiplications and d minus 1 additions. Cosine similarity needs the same work plus the two magnitudes and a division. When stored vectors are normalised once at ingestion the extra cost disappears and a plain dot product gives the same answer. Modern CPUs and GPUs also run dot products with special fused multiply add instructions which is why they are among the fastest operations in numerical computing.

![Dot product involving only simple multiplication and addition and cosine similarity requiring extra division by magnitudes](../images/dot-product/1785788186867-369802469.png)

*This computational simplicity is exactly why the dot product is favored at very large scale especially when vectors are already normalized.*

### 5.4 Where it fits in production

Searching for the stored vectors with the largest dot product to a query is called maximum inner product search. Libraries and vector databases support it directly. FAISS has `IndexFlatIP` for exact inner product search and the common pattern is to normalise vectors and then use that index to get cosine similarity.

---

## 6. Examples

### 6.1 Beginner example

The kirana bill from section 2.1 computed by hand and then with NumPy in two equivalent ways.

```python
import numpy as np

quantities = np.array([2, 1, 3])
prices = np.array([60, 150, 10])

bill_by_hand = 2 * 60 + 1 * 150 + 3 * 10
print(bill_by_hand)
print(np.dot(quantities, prices))
print(quantities @ prices)

# 300
# 300
# 300
```

### 6.2 Intermediate example

Vectors b and c below point exactly the same way as a but c is five times longer than b. The dot product grows with length while the cosine stays at 1.

```python
import numpy as np

a = np.array([1.0, 2.0, 3.0])
b = np.array([2.0, 4.0, 6.0])
c = np.array([10.0, 20.0, 30.0])

for name, other in [("b", b), ("c", c)]:
    dot = np.dot(a, other)
    cos = dot / (np.linalg.norm(a) * np.linalg.norm(other))
    print(name, "dot:", dot, "cosine:", round(cos, 4))

# b dot: 28.0 cosine: 1.0
# c dot: 140.0 cosine: 1.0
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> OpenAI's embedding models such as text-embedding-3-small return vectors already normalised to length 1. OpenAI's documentation recommends cosine similarity and notes that because the vectors are unit length a plain dot product gives the same scores and the same ranking while being slightly faster. Other models are trained for raw dot product scoring and their model cards say so. Always read the model card before you pick a metric.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example computing dot product and comparing it against cosine similarity.

```python
import numpy as np


def dot_product(a, b):
    if len(a) != len(b):
        raise ValueError("vectors must have the same length")
    total = 0.0
    for x, y in zip(a, b):
        total += x * y
    return total


vector_a = np.array([1.0, 2.0, 3.0])
vector_b = np.array([4.0, -5.0, 6.0])

print("Loop:", dot_product(vector_a, vector_b))
print("np.dot:", np.dot(vector_a, vector_b))
print("@ operator:", vector_a @ vector_b)
print("a . a equals squared norm:", vector_a @ vector_a, np.linalg.norm(vector_a) ** 2)

cosine_similarity = np.dot(vector_a, vector_b) / (np.linalg.norm(vector_a) * np.linalg.norm(vector_b))
print("Cosine similarity:", round(cosine_similarity, 4))

unit_a = vector_a / np.linalg.norm(vector_a)
unit_b = vector_b / np.linalg.norm(vector_b)
print("Dot of unit vectors:", round(unit_a @ unit_b, 4))

print("Perpendicular:", np.dot(np.array([1, 0]), np.array([0, 1])))
print("Opposite:", np.dot(np.array([1, 2]), np.array([-1, -2])))

# Loop: 12.0
# np.dot: 12.0
# @ operator: 12.0
# a . a equals squared norm: 14.0 14.0
# Cosine similarity: 0.3655
# Dot of unit vectors: 0.3655
# Perpendicular: 0
# Opposite: -5
```

### 7.2 Code explanation

- `dot_product` shows the definition directly: multiply matching positions and keep a running total. It also refuses vectors of different lengths.
- `np.dot(a, b)` and `a @ b` give the same result for 1-D arrays. Prefer `@` in new code because it reads like maths and also works for matrices.
- Dividing by the product of the two magnitudes turns the dot product into cosine similarity. Dotting the two unit vectors gives exactly the same 0.3655.
- Perpendicular vectors give 0 and opposite vectors give a negative number.

### 7.3 Best coding practices

- Confirm which metric a specific embedding model actually recommends before choosing between dot product and cosine similarity.
- Pre-normalize vectors if planning to use dot product as a faster stand-in for cosine similarity.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- NumPy: `np.dot` and the `@` operator.
- PyTorch: `torch.dot` for two 1-D tensors and `@` or `torch.matmul` for batches.
- FAISS from Meta: `IndexFlatIP` for exact maximum inner product search.
- Vector databases: Pinecone offers a dotproduct metric and Qdrant offers `Distance.DOT` and pgvector offers the `<#>` operator which returns the negative inner product.

### 8.2 Frameworks

In deep learning frameworks the dot product is built into the core layers. A linear layer is a batch of dot products between inputs and weight rows. PyTorch also ships `torch.nn.functional.scaled_dot_product_attention` which computes the q · k scores of transformer attention in one optimised call.

### 8.3 Tools

To prepare vectors for dot product search use `sklearn.preprocessing.normalize` or `model.encode(texts, normalize_embeddings=True)` in sentence-transformers. The sentence-transformers `util` module also has `dot_score` and `cos_sim` helpers so you can compare both metrics on your own data.

### 8.4 When to use each

Use the raw dot product when the model card says the model was trained for it or when your vectors are already normalised and you want the fastest scoring. Use cosine similarity when vector lengths vary for reasons that have nothing to do with relevance such as document length.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Computationally simpler and faster than cosine similarity.
- Keeps magnitude which some models use on purpose to encode popularity or confidence.
- Has a clear geometric meaning through ||a|| × ||b|| × cos(θ).

### 9.2 Drawbacks

- Sensitive to vector magnitude that can skew results if not intentionally accounted for.
- Not appropriate for embedding models specifically trained and recommended for cosine similarity.

### 9.3 Trade-offs

The dot product gives up cosine similarity's independence from length in exchange for speed and for keeping magnitude information. That is a good trade when vectors are normalised or when the model expects it. It is a bad trade when long vectors win simply because they are long.

### 9.4 Common mistakes

- Using the dot product on unnormalised vectors when the embedding model expects cosine similarity.
- Assuming the dot product and cosine similarity always give the same ranking. That is only guaranteed when all the stored vectors have the same length such as unit vectors.
- Dotting vectors of different lengths and getting a shape error or silently truncating them with a hand written loop.

---

## 10. Best Practices

### 10.1 Industry standards

Check the embedding model's documentation or model card to confirm whether dot product or cosine similarity is recommended and configure the vector index with the same metric.

### 10.2 Optimization techniques

Normalize vectors once during ingestion allowing dot product to be used efficiently as an equivalent to cosine similarity.

### 10.3 Performance recommendations

Benchmark dot product against cosine similarity for the specific embedding model in use confirming the recommended metric actually performs best.

---

## 11. Real Company Usage

### 11.1 Google

The 2017 Google paper Attention Is All You Need introduced scaled dot product attention. Every transformer since then scores each pair of tokens with q · k divided by the square root of the key dimension.

### 11.2 OpenAI

OpenAI's embedding models return unit length vectors. Its documentation recommends cosine similarity and points out that the dot product gives the same ranking for these vectors.

### 11.3 Meta

Meta AI Research open sourced FAISS which offers exact and approximate maximum inner product search through indexes such as `IndexFlatIP`.

### 11.4 Netflix

The Netflix Prize competition (2006 to 2009) popularised matrix factorisation for recommendations. In that approach the predicted rating of a user for a movie is the dot product of a learned user vector and a learned movie vector.

### 11.5 Amazon

Amazon OpenSearch Service supports k-NN vector search with an inner product space type alongside L2 and cosine.

### 11.6 Microsoft

Azure AI Search lets a vector field use dotProduct as its similarity metric alongside cosine and euclidean.

### 11.7 Production architecture

A typical production system normalises embeddings at ingestion and stores them in an inner product index. At query time it normalises the query and takes the top results by dot product which are exactly the top results by cosine similarity.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Compare dot product and cosine similarity rankings on both normalized and unnormalized vectors.

### 12.2 Step-by-step implementation

1. Create a set of vectors with varying magnitudes but some sharing similar directions.
2. Rank them by dot product against a query vector.
3. Rank the same vectors by cosine similarity against the same query.
4. Compare the two rankings and note where they differ due to magnitude differences.

```python
import numpy as np

query = np.array([1.0, 1.0])
docs = {
    "short_on_topic": np.array([0.9, 1.0]),
    "long_on_topic": np.array([3.0, 2.0]),
    "very_long_off_topic": np.array([7.0, -1.0]),
}

def cosine(a, b):
    return a @ b / (np.linalg.norm(a) * np.linalg.norm(b))

by_dot = sorted(docs, key=lambda k: query @ docs[k], reverse=True)
by_cos = sorted(docs, key=lambda k: cosine(query, docs[k]), reverse=True)
print("dot ranking:   ", by_dot)
print("cosine ranking:", by_cos)

unit = {k: v / np.linalg.norm(v) for k, v in docs.items()}
q_unit = query / np.linalg.norm(query)
by_dot_unit = sorted(unit, key=lambda k: q_unit @ unit[k], reverse=True)
print("dot on unit vectors:", by_dot_unit)
for k in docs:
    print(k, "dot:", round(float(query @ docs[k]), 2), "cos:", round(float(cosine(query, docs[k])), 3))

# dot ranking:    ['very_long_off_topic', 'long_on_topic', 'short_on_topic']
# cosine ranking: ['short_on_topic', 'long_on_topic', 'very_long_off_topic']
# dot on unit vectors: ['short_on_topic', 'long_on_topic', 'very_long_off_topic']
# short_on_topic dot: 1.9 cos: 0.999
# long_on_topic dot: 5.0 cos: 0.981
# very_long_off_topic dot: 6.0 cos: 0.6
```

Look at the results. The raw dot product puts the very long vector first even though it points well away from the query. Cosine similarity puts the short vector that points almost exactly along the query first. Once every vector is normalised the dot product ranking matches the cosine ranking exactly.

### 12.3 Production-ready approach

A production-ready approach confirms the recommended metric for its specific embedding model normalizing vectors upfront if using dot product as a proxy for cosine similarity.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is using dot product on unnormalized vectors when the embedding model actually expects cosine similarity skewing results toward longer vectors.

### 13.2 Debugging techniques

If retrieval seems biased toward certain documents regardless of relevance check whether vector magnitudes are inappropriately influencing dot product scores.

### 13.3 Monitoring

Monitor vector magnitude distributions across the knowledge base watching for significant variation that could bias dot product results.

### 13.4 Logging

Log which similarity metric dot product or cosine was used for each retrieval request supporting easier debugging.

### 13.5 Security

If your API lets clients upload raw vectors then the dot product can be gamed. A vector with a huge magnitude will score highly against almost every query and can push itself to the top of results. Validate or normalise vector norms at ingestion and reject vectors with NaN or infinite values.

### 13.6 Cost optimization

Use dot product with pre-normalized vectors for the fastest possible similarity computation at large scale.

---

## 14. Summary

### 14.1 Key takeaways

- The dot product multiplies and sums matching vector positions considering both direction and magnitude.
- It is the mathematical foundation cosine similarity builds on.
- It is faster to compute but sensitive to vector magnitude unlike cosine similarity.

### 14.2 Important points to remember

- The dot product of two unit vectors is the cosine of the angle between them.
- Always confirm which metric a specific embedding model actually recommends.
- The next lesson covers the cross product which multiplies two 3D vectors and returns a vector instead of a number.

### 14.3 Quick revision

The dot product multiplies matching positions of two vectors and adds them to give one number equal to ||a|| × ||b|| × cos(θ). Its sign tells you whether the vectors point together or apart. It is the building block of neurons and attention and vector search. It becomes cosine similarity when both vectors are unit vectors. The next lesson covers the cross product which is a different way to multiply two vectors and gives a vector as its answer.

