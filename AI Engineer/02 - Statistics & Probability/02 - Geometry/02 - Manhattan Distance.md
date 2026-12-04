# Manhattan Distance

*AI Engineer › Statistics & Probability › Geometry* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/manhattan-distance

Manhattan distance measures how far apart two points are if you can only travel along a grid horizontal and vertical moves only never a diagonal shortcut. It is named after the block-based street layout of Manhattan where a taxi has to drive around blocks rather than cutting straight through them.

![Overview of Manhattan distance](../images/manhattan-distance/1785178476840-376428335.png)

*The core ideas this lesson connects together*

---

## 1. What Manhattan Distance Measures

Where Euclidean distance measures the straight line gap between two points Manhattan distance measures the total distance traveled moving only along the axes first across then up or any combination of grid-aligned steps that adds up to the same total.

![Manhattan distance travels only along grid lines](../images/manhattan-distance/inline-42.svg)

*No diagonal shortcut only horizontal and vertical segments*

The alternate name taxicab distance comes from exactly this picture: a taxi cannot drive diagonally through a city block it can only follow the streets so its total driving distance between two intersections is the Manhattan distance between them not the Euclidean one.

This restriction to grid-aligned movement is not a limitation to work around in many real problems it is the accurate description of how movement or difference actually works that is exactly what makes Manhattan distance the correct not just convenient choice in those settings.

---

## 2. The Formula

Manhattan distance sums the absolute value of the difference along every dimension `d = absolute(x2 minus x1) plus absolute(y2 minus y1)` extended to as many dimensions as needed. Unlike Euclidean distance nothing gets squared or square rooted only added directly.

```python
import numpy as np
a = np.array([1, 2])
b = np.array([4, 6])
dist = np.sum(np.abs(a - b))
print(dist)   # 7, since |4-1| + |6-2| = 3 + 4 = 7
```

The absolute value step is essential here without it a positive gap in one dimension could cancel out a negative gap in another producing a total that understates how far apart the two points actually are.

Because nothing is squared every term contributes to the total in direct proportion to its size a linear relationship that differs meaningfully from how squared terms grow in the Euclidean formula.

---

## 3. Manhattan vs Euclidean: A Direct Comparison

For the same two points Manhattan distance is always greater than or equal to Euclidean distance since the straight line path from the Euclidean distance lesson can never be longer than any grid-restricted path between the same two points.

| Points | Euclidean distance | Manhattan distance |
|---|---|---|
| (0 0) to (3 4) | 5.0 | 7 |
| (0 0) to (5 0) | 5.0 | 5 |
| (0 0) to (1 1) | about 1.41 | 2 |

The two measures only agree exactly when the two points differ along a single dimension as the second row shows since there is no diagonal to shortcut through in that case.

> **A concrete example**
> 
> Notice the gap between the two measures grows as the point moves further off the axes. At (1 1) the ratio is already about 1.41 which is the square root of 2. For a point that differs by the same amount in every one of n dimensions the ratio is the square root of n so in 100 dimensions Manhattan distance can be up to 10 times the Euclidean distance. That is part of why the two measures can disagree more sharply as dimensionality increases.

---

## 4. Manhattan Distance in Code

Just like Euclidean distance Manhattan distance vectorizes cleanly and works identically regardless of how many dimensions are involved.

```python
import numpy as np
from scipy.spatial.distance import cityblock

rng = np.random.default_rng(0)
a = rng.random(50)
b = rng.random(50)
dist = np.sum(np.abs(a - b))   # works for any number of dimensions
print(round(dist, 4))              # 17.5923
print(round(cityblock(a, b), 4))   # 17.5923, the same result using the library name for Manhattan distance
```

The scipy name cityblock is simply another synonym for the same measure alongside Manhattan and taxicab all three names describe the identical calculation.

---

## 5. Why It Is Also Called L1 Distance

The magnitude and norm lesson covered the ordinary vector length as one specific way of measuring size technically called the L2 norm. Manhattan distance corresponds to a different norm entirely the L1 norm that sums absolute values instead of squaring and square rooting them. Manhattan distance is simply the L1 norm applied to the difference between two points the exact same relationship Euclidean distance has with the L2 norm.

```python
import numpy as np
a = np.array([1, 2])
b = np.array([4, 6])
diff = b - a
l1_distance = np.sum(np.abs(diff))          # Manhattan / L1
l2_distance = np.sqrt(np.sum(diff ** 2))     # Euclidean / L2
print(l1_distance, l2_distance)              # 7 5.0
print(np.linalg.norm(diff, ord=1), np.linalg.norm(diff))   # 7.0 5.0, the same values from the norm function
```

Naming distance measures after their underlying norm L1 for Manhattan and L2 for Euclidean is standard practice throughout machine learning libraries so recognizing this pattern early makes reading unfamiliar documentation considerably faster.

---

## 6. Robustness to Outliers

Because Euclidean distance squares every difference a single dimension with an unusually large gap dominates the total distance disproportionately. Manhattan distance using plain absolute values instead of squares weighs every dimension gap more evenly that makes it noticeably less sensitive to a single extreme outlier dimension.

> **A concrete example**
> 
> Take two points that differ by 1 in nine dimensions and by 20 in a tenth dimension. The Euclidean distance is the square root of 400 plus 9 which is about 20.22. The outlier dimension supplies 400 of the 409 squared units so about 98 percent of the total. The Manhattan distance is 20 plus 9 which is 29 and the outlier supplies about 69 percent of it. Manhattan distance still notices the big gap but the nine small gaps keep a real say in the result.

This robustness advantage is not free in datasets where large gaps genuinely reflect meaningful differences rather than noise dampening their influence with Manhattan distance can actually throw away useful signal that is why the choice between the two measures deserves real thought rather than a fixed default.

---

## 7. Manhattan Distance and Sparsity

The same L1 idea that defines Manhattan distance also shows up prominently in machine learning as L1 regularization used in Lasso regression that adds the sum of absolute values of model weights as a penalty during training. This penalty has a distinctive effect: it tends to push many weights all the way to exactly zero producing a sparse model that effectively performs feature selection on its own.

```python
import numpy as np
from sklearn.linear_model import Lasso, Ridge

rng = np.random.default_rng(0)
X = rng.standard_normal((200, 8))                       # 8 features
y = 3 * X[:, 0] - 2 * X[:, 1] + 0.5 * rng.standard_normal(200)   # only the first 2 matter

lasso = Lasso(alpha=0.1).fit(X, y)
ridge = Ridge(alpha=1.0).fit(X, y)
print(np.round(lasso.coef_, 3) + 0.0)   # [ 2.912 -1.866  0.     0.     0.     0.     0.     0.   ]
print(np.round(ridge.coef_, 3))         # [ 3.    -1.954 -0.046 -0.05   0.029 -0.018  0.022 -0.006]
```

The data was built so only the first 2 features matter. Lasso sets the other 6 weights to exactly 0 while Ridge keeps all 8 as small nonzero numbers. This sparsity-inducing behavior is a direct geometric consequence of the L1 norm shape and section 10 shows why using the diamond picture. It is one of the main reasons the L1 idea keeps appearing throughout applied machine learning.

This is in sharp contrast to L2 or Ridge regularization that shrinks weights toward zero smoothly but rarely forces any of them to land exactly on zero a distinction worth remembering whenever choosing between the two penalty types for a given model.

---

## 8. Manhattan Distance in AI Practice

- K nearest neighbour classifiers can be configured to use Manhattan distance instead of Euclidean. In scikit-learn this is metric='manhattan' or p=1 with the default Minkowski metric. It is worth trying on high dimensional count or one-hot data and on data with outliers.
- Grid-based pathfinding problems such as robot navigation restricted to horizontal and vertical moves use Manhattan distance directly as a natural exact measure of movement cost.
- Lasso regression mentioned in section 7 uses the L1 penalty to encourage simpler more interpretable models with fewer active features.
- Manhattan distance is sometimes preferred over Euclidean distance in very high dimensional spaces. A well known study by Aggarwal Hinneburg and Keim in 2001 found that lower values of p keep distances more meaningful there which ties into the curse of dimensionality covered later in this module.

Choosing which distance measure a k-NN classifier should use is often decided empirically by comparing validation accuracy under Manhattan versus Euclidean distance rather than by theory alone since the better choice genuinely depends on how the specific dataset is shaped.

---

## 9. The Broader Minkowski Family

Manhattan and Euclidean distance look like two separate formulas but they are members of one family. The only thing that changes between them is the power each difference is raised to before adding. Seeing them this way makes it easy to understand a third common measure Chebyshev distance and to read the p parameter that scikit-learn and SciPy expose.

---

### 9.1 Manhattan and Euclidean as Two Special Cases

Manhattan distance and Euclidean distance are both special cases of a broader family called the Minkowski distance parameterized by a number p: raise every difference to the power p sum them then take the p-th root. Setting p to 1 gives Manhattan distance exactly and setting p to 2 gives Euclidean distance exactly.

```python
import numpy as np

def minkowski(a, b, p):
    return np.sum(np.abs(a - b) ** p) ** (1 / p)

a = np.array([1, 2])
b = np.array([4, 6])
print(minkowski(a, b, 1))    # 7.0, Manhattan distance
print(minkowski(a, b, 2))    # 5.0, Euclidean distance
print(minkowski(a, b, 10))   # 4.021974149822332, already close to the largest gap
print(np.max(np.abs(a - b))) # 4, Chebyshev distance
```

Higher values of p push the formula to weigh the single largest dimension gap even more heavily in the limit approaching a measure called Chebyshev distance that considers only the single largest dimension difference and ignores every other dimension entirely.

Chebyshev distance the extreme case as p grows very large is used in practice for problems like king moves on a chessboard where the cost of a move is determined entirely by whichever single axis requires the most steps horizontal or vertical not by their sum.

Setting p below 1 is technically possible but the result is no longer a proper distance because the triangle inequality fails. With p equal to 0.5 the distance from (0 0) to (1 1) comes out as 4 while going through (1 0) costs only 1 plus 1 which is 2. A detour should never be shorter than the direct route so p is almost always kept at 1 or above in practice.

---

## 10. The Shape of a Manhattan Distance Ball

One vivid way to see the difference between Manhattan and Euclidean distance is to draw every point that sits exactly distance 1 away from the origin under each measure. Under Euclidean distance that set of points forms a perfect circle. Under Manhattan distance the same set of points forms a diamond a square rotated 45 degrees.

![Points at distance 1 from the origin](../images/manhattan-distance/inline-43.svg)

*Euclidean gives a circle Manhattan gives a diamond both centered on the same origin*

This picture explains section 6 directly: the diamond shape reaches its corners along the axes and pulls inward along the diagonals meaning any single dominant dimension contributes to the boundary more gently than the circle does.

Every point on the diamond boundary satisfies the same equation absolute x plus absolute y equals 1 a direct visual proof of the Manhattan distance formula from section 2 applied specifically to points exactly 1 unit from the origin.

---

## 11. Manhattan Distance with Sparse and Text Data

Text represented as word count vectors where most entries are 0 and only a handful of words actually appear in a given document is a case where Manhattan distance gives a very readable answer. Since most dimensions are 0 in both vectors the sum of absolute differences simply counts how many word occurrences differ. For comparing whole documents of different lengths cosine similarity from the next lesson is the more common default because a long document and a short one on the same topic would otherwise look far apart under any of these distances.

```python
import numpy as np
doc1 = np.array([2, 0, 1, 0, 3])   # word counts for document 1
doc2 = np.array([1, 0, 1, 1, 3])   # word counts for document 2
print(np.sum(np.abs(doc1 - doc2)))   # 2, a simple, interpretable count of total word-count disagreement
```

This same reasoning extends to any high dimensional mostly-zero feature representation one-hot encoded categorical variables being a particularly common example throughout applied machine learning pipelines.

---

## 12. Manhattan Distance and Median-Based Clustering

The k-means algorithm updates each cluster center to the mean of its assigned points which is the natural choice when minimizing the total squared Euclidean distance. A variant called k-medians instead updates each cluster center to the median of its assigned points along each dimension which is the natural choice when minimizing total Manhattan distance. It inherits the same outlier robustness advantage covered in section 6.

> **A concrete example**
> 
> A cluster containing the values 1 2 3 4 and 100 has a mean of 22 dragged far from where most of the points actually sit but a median of 3 squarely in the middle of the typical values. K-medians built around Manhattan distance naturally resists this kind of outlier distortion the way k-means built around Euclidean distance does not.

Choosing between k-means and k-medians in practice often comes down to whether the dataset is expected to contain extreme outliers exactly the same tradeoff between Euclidean and Manhattan distance covered back in section 6.

---

## 13. A Worked Example

Compute both the Manhattan and Euclidean distance between the points (2 3 1) and (5 7 1) and check each step with a table.

```python
import numpy as np
a = np.array([2, 3, 1])
b = np.array([5, 7, 1])
manhattan = np.sum(np.abs(a - b))
euclidean = np.linalg.norm(a - b)
print(manhattan, euclidean)   # 7 5.0
```

| Dimension | Absolute difference | Squared difference |
|---|---|---|
| x | 3 | 9 |
| y | 4 | 16 |
| z | 0 | 0 |

Manhattan distance sums the absolute differences directly to 7 while Euclidean distance takes the square root of the sum of squares to reach 5 confirming Manhattan distance is always at least as large as established in section 3.

The differences here are 3 4 and 0 which is the same 3 4 5 triangle as section 2 and the delivery story in the Euclidean distance lesson with a third dimension that does not change. Recognising such patterns is a quick way to check an answer by hand before trusting the code.

---

## 14. Common Mistakes

- Assuming Manhattan and Euclidean distance always give proportionally similar rankings they can disagree on which of two candidate points is closer especially in higher dimensions.
- Forgetting the absolute value in the formula and accidentally summing signed differences that can partially cancel out and produce a meaninglessly small result.
- Applying Manhattan distance where the underlying real world movement genuinely allows diagonal shortcuts mismatching the distance measure to the actual geometry of the problem.
- Confusing Manhattan distance with the L1 norm of a single vector they are the same formula but the norm measures a vector length from the origin while distance measures the gap between two arbitrary points.

It is also worth remembering that Manhattan distance is not automatically the safer or more correct choice just because it is more outlier robust some problems genuinely have a diagonal straight-line notion of closeness that Manhattan distance would misrepresent.

---

## 15. Practice: Compute Both Distances

Take the points (0 0) and (3 4) already familiar from the Euclidean distance lesson and compute the Manhattan distance between them.

```python
import numpy as np
a = np.array([0, 0])
b = np.array([3, 4])
print(np.sum(np.abs(a - b)))   # 7
```

- Comparing this result 7 against the Euclidean distance of exactly 5 for the same two points reinforces the always-greater-or-equal relationship covered in section 3.

Now compute the Manhattan distance for the points (0 0) and (5 0) as well and notice it comes out equal to the Euclidean distance for that pair exactly the single-dimension agreement case noted in section 3.

---

## Key Takeaway

Manhattan distance sums the absolute differences across every dimension corresponding to travel restricted to grid lines rather than a direct diagonal path. It is always at least as large as Euclidean distance for the same two points more robust to a single extreme outlier dimension and closely tied to L1 regularization and the sparse feature-selecting behavior that comes with it.

The diamond-shaped unit ball from section 10 is worth keeping as a mental image whenever choosing between distance measures it makes the outlier robustness from section 6 and the sparsity connection from section 7 feel like the same underlying geometric fact rather than two separate coincidences.

Together with Euclidean distance from the previous lesson and cosine similarity and cosine distance immediately ahead Manhattan distance rounds out the standard toolkit for measuring how close or how far apart two points or vectors are each suited to a different kind of data and a different notion of closeness.

Choosing between Manhattan Euclidean or one of the other Minkowski family members from section 9 is rarely a purely mathematical decision it depends on what kind of movement error or difference actually makes sense for the data and task at hand.

