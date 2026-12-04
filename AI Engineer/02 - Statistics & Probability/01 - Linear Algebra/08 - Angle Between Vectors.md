# Angle Between Vectors

*AI Engineer › Statistics & Probability › Linear Algebra* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/angle-between-vectors

The geometric dot product formula from the Dot Product lesson `a · b = ||a|| × ||b|| × cos(θ)` has everything needed to measure the angle θ between two vectors. That measurement turns out to be the single most widely used similarity score in AI: cosine similarity.

![The dot product and magnitudes combining into cosine similarity that gives the angle between two vectors](../images/angle-between-vectors/1785178384454-520277972.png)

*This lesson builds this exact chain one step at a time.*

---

## 1. Solving for the Angle

Divide both sides of the formula by ||a|| × ||b|| and the cosine of the angle is left on its own: cos(θ) = (a · b) / (||a|| × ||b||). Then arccos turns that cosine back into an angle.

```python
import numpy as np

a = np.array([4, 3])
b = np.array([1, 4])
cos_angle = a.dot(b) / (np.linalg.norm(a) * np.linalg.norm(b))
print(cos_angle)   # 0.7761140001162655  about 0.776

angle_radians = np.arccos(np.clip(cos_angle, -1.0, 1.0))
angle_degrees = np.degrees(angle_radians)
print(angle_degrees)   # 39.0938588862295  about 39.1 degrees
```

Every piece of this formula has already appeared in this module. The dot product on top comes from the Dot Product lesson and the two magnitudes on the bottom come from the Magnitude (Norm) lesson. Nothing new had to be invented. This lesson simply combines two familiar ideas into one useful number.

Note that arccos only accepts inputs between -1 and 1. Tiny floating point rounding errors can make a cosine that should be exactly 1 come out as 1.0000000000000002 and then `np.arccos` returns nan with a warning. Clipping the value into the valid range with `np.clip` before calling arccos is a small but necessary defensive step in production code.

---

### 1.1 Sanity Checking the Formula

It is worth confirming this formula against a case where the answer is obvious without any calculation at all. Two identical vectors point in exactly the same direction an angle of 0 degrees and cosine of 0 degrees is exactly 1.

```python
import numpy as np

def cosine_similarity(a, b):
    return a.dot(b) / (np.linalg.norm(a) * np.linalg.norm(b))

a = np.array([3, 4])
print(cosine_similarity(a, a))       # 1.0, a vector is perfectly similar to itself
print(cosine_similarity(a, 2 * a))   # 1.0, doubling the length changes nothing
```

A second useful sanity check goes the other direction: doubling the length of one of the two vectors without changing its direction should leave the cosine similarity completely unchanged since magnitude cancels out of the formula entirely.

Run these checks whenever you implement cosine similarity for the first time in a new codebase: identical vectors should give 1 and perpendicular vectors should give 0. It is a cheap way to catch a bug before it shows up as confusing search results.

---

### 1.2 Seeing the Angle Directly

![Two vectors a and b drawn from the same origin with the angle between them highlighted](../images/angle-between-vectors/inline-25.svg)

*The formula from this lesson computes exactly this angle without needing a protractor.*

---

## 2. This Formula Is Cosine Similarity

In practice almost nobody bothers taking the extra arccos step to get the angle in degrees. The cosine value itself before converting it to an angle is exactly what is called **cosine similarity** and it is already a perfectly useful similarity score on its own.

```python
import numpy as np

def cosine_similarity(a, b):
    return a.dot(b) / (np.linalg.norm(a) * np.linalg.norm(b))

a = np.array([4, 3])
b = np.array([1, 4])
print(cosine_similarity(a, b))   # 0.7761140001162655
```

The angle in degrees is not wrong it is just usually more information than is needed. Ranking a hundred documents by how similar they are to a search query only requires comparing scores against each other and a plain cosine value sorts them exactly as well as converting every one of them to degrees first would while skipping an unnecessary computation.

Be precise about the name. Cosine similarity always means the cosine value and never the angle in degrees even though both come from the same formula. Saying the cosine similarity is 45 degrees is a category mistake. The similarity is the cosine number itself which always lies between -1 and 1.

---

## 3. The Range of Cosine Similarity

Because cosine only ever ranges between -1 and 1 the resulting score is easy to interpret at a glance without needing any extra context about the vectors involved.

![A number line from -1 to 1 labeled opposite at -1 unrelated at 0 and identical at 1](../images/angle-between-vectors/inline-26.svg)

*Cosine similarity always lands somewhere on this same fixed scale regardless of how large the original vectors were.*

| Cosine similarity | Meaning |
|---|---|
| 1 | Pointing in exactly the same direction |
| 0 | Perpendicular no directional relationship at all |
| -1 | Pointing in exactly opposite directions |

It helps to see a couple of intermediate values too not just the three extremes. A cosine similarity around 0.9 describes two vectors that are closely aligned but not perfectly identical the kind of score a strong but imperfect search match typically produces. A score around 0.1 describes two vectors that are nearly but not quite exactly unrelated.

```python
import numpy as np

def cosine_similarity(a, b):
    return a.dot(b) / (np.linalg.norm(a) * np.linalg.norm(b))

perpendicular_a = np.array([1, 0])
perpendicular_b = np.array([0, 1])
print(cosine_similarity(perpendicular_a, perpendicular_b))   # 0.0

opposite_a = np.array([1, 0])
opposite_b = np.array([-1, 0])
print(cosine_similarity(opposite_a, opposite_b))   # -1.0
```

It is worth remembering that this fixed range is precisely what makes cosine similarity so easy to compare across completely different pairs of vectors unlike a raw dot product or a raw distance whose typical range depends entirely on how large the specific vectors happen to be.

---

## 4. Why Cosine Similarity Ignores Magnitude

Dividing by both magnitudes in the formula cancels out length entirely leaving a score that depends only on direction. Two vectors pointing the exact same way get a cosine similarity of 1 whether one of them is twice as long as the other or a hundred times as long.

This single sentence is worth reading twice: cosine similarity is not measuring how big or small either vector is at all only how similarly they are oriented that is precisely the property that makes it useful for comparing things of very different sizes like a short query against a long document.

---

### 4.1 A Concrete Case Where This Matters

Picture two documents about the same narrow topic one a short summary and one a much longer article repeating the same key terms many more times. Their word-frequency vectors point in almost the same direction since they emphasize the same words but the longer document vector has a much larger magnitude simply from repeating words more.

```python
import numpy as np

def cosine_similarity(a, b):
    return a.dot(b) / (np.linalg.norm(a) * np.linalg.norm(b))

short_doc = np.array([2, 1, 0])
long_doc = np.array([20, 10, 0])
print(cosine_similarity(short_doc, long_doc))   # 0.9999999999999999  identical direction up to rounding

print(np.linalg.norm(short_doc - long_doc))     # 20.12461179749811  a large Euclidean distance
```

Cosine similarity correctly recognizes these two documents as topically identical scoring them a perfect 1 while a raw distance measurement would report them as very far apart purely because of their different lengths. This is exactly why text and embedding comparison almost always reaches for cosine similarity over plain distance.

---

### 4.2 When Magnitude Should Not Be Ignored

This is a real trade not a free upgrade the same caution raised in the unit vector lesson about normalizing. If the length of a vector was deliberately encoding something meaningful a confidence score a popularity weight cosine similarity throws that information away by design. It is the right tool specifically when direction alone is what should count.

---

### 4.3 When Euclidean Distance Is Actually the Right Choice

This does not mean Euclidean distance is the wrong tool in general. It answers a different question and the Geometry module covers it fully. When the actual size of a vector matters Euclidean distance is the better choice. Raw sensor readings are an example because their magnitude reflects a real physical quantity. Cosine similarity would wrongly treat very different readings as identical just because they point the same way.

A genuinely practical rule of thumb: reach for cosine similarity when comparing things like documents embeddings or preferences where only relative emphasis or direction matters and reach for Euclidean distance when comparing things like physical measurements or coordinates where absolute scale is itself part of the meaning.

---

## 5. Cosine Similarity vs Cosine Distance

A closely related term **cosine distance** is simply `1 minus the cosine similarity` converting the similarity score into something that behaves like a distance instead where 0 means identical and larger numbers mean less similar. Both terms show up constantly in library documentation and it is worth checking which one a specific function actually returns before assuming.

```python
import numpy as np

def cosine_similarity(a, b):
    return a.dot(b) / (np.linalg.norm(a) * np.linalg.norm(b))

a = np.array([4, 3])
b = np.array([1, 5])
similarity = cosine_similarity(a, b)
distance = 1 - similarity
print(distance)   # 0.25475868647490063
```

Libraries do not agree on this. `scipy.spatial.distance.cosine(a, b)` returns the cosine distance (0.2548 for the vectors above) while `sklearn.metrics.pairwise.cosine_similarity` returns the similarity (0.7452). Check the documentation once for whichever function you use. Mixing them up makes similar items look dissimilar and the reverse.

A related but distinct term worth being aware of angular distance goes one step further than cosine distance actually converting all the way back to a true angle measured in radians or degrees. It shows up less often in everyday AI code than plain cosine similarity or cosine distance but the name is worth recognizing if it appears in a research paper or an unfamiliar library.

A quick way to remember which direction each one goes: similarity behaves like a score higher is better matching how the word similarity is normally used in conversation; distance behaves like well a distance lower means closer and therefore better.

---

## 6. Real-World Use: Semantic Search and Recommendations

- Semantic search: ranking documents by cosine similarity between their embedding and a query embedding.
- Recommendation systems: finding items whose embeddings have the highest cosine similarity to a user preference vector.
- Duplicate detection: flagging two pieces of text as near-duplicates when their embeddings are extremely close to a cosine similarity of 1.
- Clustering: grouping embeddings that have high cosine similarity to each other into the same group.

![A pipeline diagram: a query gets embedded into a vector compared by cosine similarity against every stored vector ranked and the top matches returned](../images/angle-between-vectors/1785178386933-338602527.png)

*This is the exact pipeline running behind most semantic search features you have ever used.*

Every one of these examples is really the same underlying operation applied to a different kind of embedding word embeddings for search item embeddings for recommendations document embeddings for duplicate detection all compared the exact same way with the same formula regardless of what the embedding actually represents.

```python
import numpy as np

documents = ["budget laptop under 40000", "gaming laptop review", "best mango recipes", "cheap student notebook pc"]
document_embeddings = np.array([
    [0.9, 0.1, 0.0],
    [0.6, 0.7, 0.0],
    [0.0, 0.1, 0.9],
    [0.8, 0.2, 0.1],
])
query_embedding = np.array([1.0, 0.3, 0.0])   # stand-in for the embedding of "best budget laptop"

doc_units = document_embeddings / np.linalg.norm(document_embeddings, axis=1, keepdims=True)
query_unit = query_embedding / np.linalg.norm(query_embedding)
scores = doc_units @ query_unit

top_indices = np.argsort(scores)[::-1][:3]
for i in top_indices:
    print(round(float(scores[i]), 3), documents[i])

# 0.992 cheap student notebook pc
# 0.984 budget laptop under 40000
# 0.842 gaming laptop review
```

These toy embeddings have 3 numbers each so the example runs anywhere. A real system would get 384 or more numbers per text from an embedding model. Notice the trick: normalise every vector once and then one matrix product gives every cosine score. Even so scoring every stored vector does not scale to hundreds of millions of documents. That is the problem approximate nearest neighbour search solves and the ANN Search Mathematics module of this course covers it.

---

## 7. A Worked Example

Compute the cosine similarity between A at `(4, 3)` and B at `(1, 5)` the two vectors used throughout this module.

```python
import numpy as np

def cosine_similarity(a, b):
    return a.dot(b) / (np.linalg.norm(a) * np.linalg.norm(b))

a = np.array([4, 3])
b = np.array([1, 5])
print(cosine_similarity(a, b))   # 0.7452413135250994  about 0.745
```

A cosine similarity of about 0.745 is an angle of roughly 42 degrees. It confirms what the earlier diagrams suggested: A and B point in somewhat similar but clearly different directions and are closer to aligned than to perpendicular.

---

### 7.1 Comparing Against a Third Vector

Bring in vector C at (3 1) from the Vector Representation lesson so all three pairs can be compared at once.

```python
import numpy as np

def cosine_similarity(a, b):
    return a.dot(b) / (np.linalg.norm(a) * np.linalg.norm(b))

a = np.array([4, 3])
b = np.array([1, 5])
c = np.array([3, 1])
print(cosine_similarity(a, c))   # 0.9486832980505138  about 0.949, closely aligned
print(cosine_similarity(b, c))   # 0.49613893835683387  about 0.496, much less aligned
```

This confirms the visual instinct from the vector representation lesson diagram showing three vectors together: C leans toward A direction far more than toward B.

Notice how much faster and cleaner this is than trying to compare three vectors using Euclidean distance while their magnitudes differ cosine similarity gives every pairwise comparison the exact same fair scale-free footing.

---

## 8. Practice: Estimate the Similarity

Without computing anything just from picturing the arrows would you expect the cosine similarity between `(1, 0)` and `(0.9, 0.1)` to be closer to 1 0 or -1? Check your instinct below.

> **Answer**
> 
> Very close to 1. Both vectors point almost entirely along the x-axis with only a tiny difference in the y-component so they are nearly though not perfectly aligned. Computing it directly confirms this: the cosine similarity comes out to about 0.994.

---

## 9. A Deeper Practice: Ranking Three Vectors

Given a query vector Q at (2 2) and two candidates X at (3 3) and Y at (0 4) which candidate would a search system relying on cosine similarity rank first? Decide before computing anything.

> **Answer**
> 
> X should rank first. X at (3 3) points in exactly the same direction as Q at (2 2) just longer so the cosine similarity comes out to a perfect 1.0. Y at (0 4) points mostly straight up a noticeably different direction from Q diagonal lean giving a lower score around 0.707.

This kind of ranking exercise done mentally before ever running code is exactly the skill that makes debugging a misbehaving search or recommendation feature faster later since a strong intuition for what the scores should roughly look like makes a genuinely wrong result stand out immediately.

---

## 10. Common Mistakes

- Forgetting to divide by both magnitudes and accidentally using the plain dot product where cosine similarity was actually needed.
- Confusing cosine similarity higher means more similar with cosine distance lower means more similar.
- Assuming a cosine similarity of 0 means the two vectors are identical 0 actually means unrelated 1 means identical.
- Comparing raw unnormalized magnitude-sensitive distances between embeddings from a model where only direction was ever meant to carry meaning.

Reviewing these mistakes specifically before shipping any feature that compares embeddings search recommendations deduplication is worth the few minutes it takes since a subtle mixup between similarity and distance conventions is one of the more common quietly shipped bugs in real embedding-based systems.

---

## Key Takeaway

The angle between two vectors comes directly from rearranging the geometric dot product formula and the cosine of that angle without needing to compute the actual angle in degrees is exactly what is called cosine similarity ranging from -1 opposite through 0 unrelated to 1 identical direction.

Because dividing by both magnitudes cancels out length entirely cosine similarity measures pure direction that is precisely why it is the standard tool for comparing embeddings in semantic search recommendations and clustering situations where what something means matters far more than how large its vector happens to be.

This lesson closes out the vector operations of this module: magnitude and unit vectors and addition and subtraction and the dot product and the cross product and now the angle between vectors. The next lesson Matrix Addition moves on to matrices. Cosine similarity and cosine distance return in the Geometry module where they get their own lessons.

If only one formula from this entire lesson is remembered going forward it should be this one: divide the dot product of two vectors by the product of their magnitudes and the result tells you on a fixed easy to interpret scale exactly how aligned those two vectors truly are.

