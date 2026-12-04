# Minkowski Distance

*AI Engineer › Statistics & Probability › Similarity & Distance Metrics* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/math-statistics/minkowski-distance

Minkowski distance is not one distance measure but an entire family of them tied together by a single tunable parameter p. Instead of learning a new formula for every notion of distance you encounter Minkowski distance shows that many of the most common ones including the two you already met in the Geometry module are just special cases of the same underlying expression. Understanding this one general formula means understanding an entire family of distances at once and it explains why Euclidean and Manhattan distance feel like siblings rather than unrelated ideas.

![Overview of the Minkowski distance family](../images/minkowski-distance/1785439731266-374729787.png)

*One formula three familiar distances depending on the value of p*

---

## 1. What Minkowski Distance Generalizes

The Manhattan Distance lesson in the Geometry module already briefly introduced the Minkowski family as the general pattern behind Manhattan and Euclidean distance. This lesson picks that thread up properly: Minkowski distance is a single parameterized formula and by plugging in different values of a parameter p it produces Manhattan distance Euclidean distance Chebyshev distance and an entire continuum of distances in between.

This matters for more than mathematical tidiness. In practice p becomes a tunable knob: instead of being locked into exactly Euclidean or exactly Manhattan geometry a system can choose whichever p best matches how it wants to penalize differences across dimensions and even treat p itself as something to tune like any other hyperparameter.

> **Why call it a family**
> 
> A "family" of distances means every member shares the same structural formula but behaves differently depending on one parameter. Minkowski distance is the parent formula; Manhattan and Euclidean distance are two specific children of it.

---

## 2. The Minkowski Formula

For two points x and y in n-dimensional space the Minkowski distance of order p is defined as: take the absolute difference between each corresponding pair of coordinates raise each of those absolute differences to the power p sum all of those powered terms together and finally take the p-th root of that sum.

```text
Minkowski distance formula (order p):

D(x, y) = ( sum over i of |x_i - y_i|^p )^(1/p)

where:
  x, y  are two n-dimensional points
  x_i, y_i are their i-th coordinates
  p     is a positive real number (the "order")
```

Every piece of this formula has a role. The absolute value |x_i minus y_i| ensures each per-coordinate gap is treated as a nonnegative distance regardless of direction. Raising to the power p controls how much weight large gaps get relative to small ones. The outer p-th root rescales the summed powers back down so the result behaves like an actual distance rather than an inflated or shrunk quantity.

---

### 2.1 Reading the Formula as Two Steps

It helps to mentally split the formula into two stages. First an inner aggregation stage combines all n per-coordinate absolute differences into a single number by raising each to the power p and summing. Second an outer normalization stage takes the p-th root of that sum so the final number scales like a distance. Doubling every coordinate gap exactly doubles the resulting distance for every p rather than multiplying it by 2 to the power p.

---

### 2.2 Units and Scale Sensitivity

Because every coordinate difference enters the formula on the same footing Minkowski distance is sensitive to the scale each dimension is measured in. A dimension measured in kilometers will contribute far larger raw differences than a dimension measured in meters even if the two represent comparable variation so features are usually standardized to a common scale before computing any Minkowski distance including Manhattan and Euclidean distance as special cases.

---

## 3. Setting p Equal to 1: Recovering Manhattan Distance

When p equals 1 the Minkowski formula reduces exactly to the Manhattan distance already covered in the Geometry module. Raising each absolute difference to the power 1 leaves it unchanged and taking the first root of a sum is simply the sum itself so the formula collapses to the plain sum of absolute coordinate differences.

```text
# Minkowski distance with p = 1 collapses to Manhattan distance
D(x, y) = ( sum |x_i - y_i|^1 )^(1/1)
        = sum |x_i - y_i|
        = Manhattan distance
```

Geometrically this is the "city block" distance: movement is only ever allowed along the coordinate axes never diagonally exactly as the Manhattan distance lesson describes for navigating a grid of streets.

---

## 4. Setting p Equal to 2: Recovering Euclidean Distance

When p equals 2 the formula becomes the familiar Euclidean distance from the Geometry module: square each coordinate difference sum the squares then take the square root. This is exactly the straight line ruler distance between two points generalized to any number of dimensions.

```text
# Minkowski distance with p = 2 collapses to Euclidean distance
D(x, y) = ( sum |x_i - y_i|^2 )^(1/2)
        = sqrt( sum (x_i - y_i)^2 )
        = Euclidean distance
```

It is worth pausing on how close p equals 1 and p equals 2 are as formulas differing only in the exponent and the corresponding root yet how differently they behave geometrically: Manhattan distance follows a grid Euclidean distance cuts straight through space. That entire shift in geometric behavior comes purely from changing one number p from 1 to 2.

---

## 5. The Limiting Case: Chebyshev Distance as p Approaches Infinity

As p grows larger and larger without bound the Minkowski formula approaches a third different distance called Chebyshev distance that simply equals the single largest absolute coordinate difference among all the dimensions. Every other smaller per-coordinate difference effectively gets washed out and ignored as p tends to infinity.

The intuition is that raising a set of nonnegative numbers to a very large power p makes the largest number in the set dominate the sum overwhelmingly since exponential growth widens the gap between the largest term and every smaller one. Taking the p-th root at the end then recovers just that dominant term undoing the exponential blow up and leaving the plain maximum behind.

```text
# As p approaches infinity, Minkowski distance approaches Chebyshev distance
D_infinity(x, y) = max over i of |x_i - y_i|

# Chebyshev distance answers: "what is the single worst,
# largest coordinate mismatch between x and y?"
```

> **Chebyshev distance intuition**
> 
> Chebyshev distance is sometimes called the "chessboard distance" since it equals the minimum number of king moves needed to travel between two squares on a chessboard where a king can move one square in any direction including diagonally.

---

## 6. How the Parameter p Shapes Sensitivity to Large Differences

Moving p from 1 upward continuously changes how much a distance measure "cares" about a single large per-coordinate gap versus many small ones spread across dimensions. At p equals 1 every unit of difference in any coordinate contributes equally to the total no matter how it is distributed. At p equals 2 larger individual differences get squared and therefore count disproportionately more than the same total difference spread thinly across many coordinates.

As p keeps increasing beyond 2 this effect intensifies further until at the extreme of p approaching infinity only the single largest difference matters at all and every other coordinate is entirely ignored. This gives a practical mental model: low p values reward being close on average across all dimensions while high p values punish being far off in even just one dimension.

| p value | Named distance | Sensitivity behavior |
|---|---|---|
| p = 1 | Manhattan distance | Every coordinate gap counts equally regardless of size |
| p = 2 | Euclidean distance | Larger gaps count more than proportionally due to squaring |
| p = 3 4... | General Minkowski distance | Increasingly dominated by the largest gaps |
| p to infinity | Chebyshev distance | Only the single largest coordinate gap matters |

---

### 6.1 A Small Numeric Illustration

Compare two coordinate difference patterns that both sum to 8 under p equals 1: pattern A has differences (4 4) and pattern B has differences (7 1). At p equals 1 both patterns give the same total distance of 8. But at p equals 2 pattern A gives sqrt(16 + 16) which is about 5.66 while pattern B gives sqrt(49 + 1) which is about 7.07 showing how squaring makes one large gap costlier than two medium gaps of the same total size.

---

## 7. Implementing a General Minkowski Distance Function

A single function can implement the entire Minkowski family taking p as a parameter with the special case p approaching infinity handled separately as Chebyshev distance since it is a mathematical limit rather than something computed by literally plugging in a huge number.

```python
import math

def minkowski_distance(x, y, p):
    """General Minkowski distance of order p between equal-length
    numeric sequences x and y. Use p = float('inf') for Chebyshev
    distance, since the limiting case is not computed by the same
    sum-and-root formula as finite p."""
    if len(x) != len(y):
        raise ValueError("x and y must have the same number of dimensions")

    if p == float('inf'):
        return max(abs(xi - yi) for xi, yi in zip(x, y))

    total = sum(abs(xi - yi) ** p for xi, yi in zip(x, y))
    return total ** (1 / p)

# p = 1 gives Manhattan distance, p = 2 gives Euclidean distance
point_a = [1, 2, 3]
point_b = [4, 6, 3]

print("p=1 (Manhattan):", minkowski_distance(point_a, point_b, 1))
print("p=2 (Euclidean):", minkowski_distance(point_a, point_b, 2))
print("p=4:", minkowski_distance(point_a, point_b, 4))
print("p=infinity (Chebyshev):", minkowski_distance(point_a, point_b, float('inf')))

# p=1 (Manhattan): 7.0
# p=2 (Euclidean): 5.0
# p=4: 4.284572294953817
# p=infinity (Chebyshev): 4
```

---

### 7.1 Why p Approaching Infinity Needs a Separate Branch

Computing the formula literally with a very large finite p such as p equals 1000 breaks down quickly. For the gaps 3 4 and 0 the term 4 to the power 1000 is far beyond the largest float which is about 1.8 times 10 to the power 308 so Python raises an OverflowError. Well written implementations detect the p equals infinity case explicitly and simply return the maximum absolute coordinate difference directly.

---

## 8. Fractional p Values and Where the "Distance" Label Breaks Down

The Minkowski formula is defined for any p greater than 0 including fractional values like p equals 0.5. These fractional cases occasionally appear in specialized machine learning research aiming to weight small differences more heavily relative to large ones the opposite emphasis from large p values.

However once p drops below 1 the resulting formula technically stops satisfying the triangle inequality one of the defining mathematical requirements for something to formally count as a distance metric. In practice this means fractional p values under 1 can behave in mathematically unintuitive ways such as producing a shorter "distance" for a path that visits an intermediate point than for a direct path and they are used carefully and rarely outside of specific research contexts.

> **When p is less than 1**
> 
> The triangle inequality states that the direct distance between two points should never exceed the sum of the distances through some third point. Minkowski distance only guarantees this property for p greater than or equal to 1 that is why p values of 1 and 2 dominate practical usage.

---

## 9. Minkowski Distance and the Lp Norm Notation

Minkowski distance is frequently written using Lp norm notation where the distance between x and y is expressed as the Lp norm of the difference vector written as the double bar notation taken to the power p. In this notation Manhattan distance is called the L1 norm of the difference Euclidean distance is the L2 norm and Chebyshev distance is referred to as the L-infinity norm.

```text
Lp norm notation for Minkowski distance:

||x - y||_p  =  ( sum |x_i - y_i|^p )^(1/p)

L1 norm   ->  Manhattan distance   (p = 1)
L2 norm   ->  Euclidean distance   (p = 2)
L-infinity norm -> Chebyshev distance (p -> infinity)
```

This notation is common in machine learning papers and library documentation so recognizing "L1 distance" as another name for Manhattan distance and "L2 distance" as another name for Euclidean distance is a useful piece of translation between the geometric names used so far and the norm based names used in more formal or research oriented material.

---

### 9.1 Reading Library Documentation

When a machine learning library documents a distance metric parameter it commonly lists options like "minkowski" "euclidean" "manhattan" "chebyshev" and expects a value of p only when "minkowski" is chosen directly. Recognizing that "euclidean" and "manhattan" are just named shortcuts for minkowski with p equals 2 and p equals 1 respectively avoids confusion about why changing a single p parameter can silently reproduce the same results as switching the metric name entirely.

```python
from scipy.spatial.distance import chebyshev, cityblock, euclidean, minkowski

a = [1, 2, 3]
b = [4, 6, 3]

print(minkowski(a, b, p=1), cityblock(a, b))   # 7.0 7
print(minkowski(a, b, p=2), euclidean(a, b))   # 5.0 5.0
print(chebyshev(a, b))                          # 4
```

SciPy shows the same naming in code. `cityblock` is the Manhattan name and it returns exactly what `minkowski` returns with p equals 1. `euclidean` matches p equals 2 and `chebyshev` gives the p to infinity limit. These are the same numbers the hand written function produced in section 7.

---

## 10. Choosing p in Practice

In the overwhelming majority of real systems p is set to either 1 or 2 since these two cases have simple geometric meaning well understood computational properties and long established theory behind them. Euclidean distance p equals 2 is the default choice whenever there is no strong reason to prefer something else largely because it matches everyday geometric intuition and works cleanly with many downstream mathematical tools such as gradient based optimization.

Manhattan distance p equals 1 tends to be preferred when data has many dimensions or contains outliers since it grows only linearly with per-coordinate differences rather than squaring them making it comparatively less sensitive to any single dimension having an unusually large gap. Chebyshev distance the p to infinity extreme is chosen specifically in settings where the worst single mismatch across dimensions is what actually matters such as certain manufacturing tolerance checks or grid based pathfinding.

- p = 1 (Manhattan): favored with high dimensional or sparse data and when robustness to outlier dimensions matters.
- p = 2 (Euclidean): the default general purpose choice matching everyday geometric distance.
- p = infinity (Chebyshev): chosen when only the single largest per-coordinate mismatch is meaningful.
- Other p values: rare mostly confined to specialized research settings tuning sensitivity to outlying coordinates.

---

### 10.1 Cross-Validating the Choice of p

When it is unclear whether p equals 1 or p equals 2 will work better for a given nearest neighbor style task a small grid search over a handful of candidate p values evaluated against a held out validation set using whatever downstream metric matters such as classification accuracy is a cheap and common way to settle the question empirically rather than by intuition alone.

```python
from sklearn.datasets import load_wine
from sklearn.model_selection import train_test_split
from sklearn.neighbors import KNeighborsClassifier
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

X, y = load_wine(return_X_y=True)
X_train, X_val, y_train, y_val = train_test_split(X, y, test_size=0.3, random_state=42, stratify=y)

for candidate_p in [1, 2, 3]:
    model = make_pipeline(
        StandardScaler(),
        KNeighborsClassifier(n_neighbors=5, metric="minkowski", p=candidate_p),
    )
    model.fit(X_train, y_train)
    print(f"p={candidate_p} validation accuracy: {model.score(X_val, y_val):.3f}")

# p=1 validation accuracy: 0.981
# p=2 validation accuracy: 0.944
# p=3 validation accuracy: 0.926
```

On this 13 feature wine dataset Manhattan distance wins clearly. The features are standardised first as section 2.2 recommends because otherwise the large proline values would decide every distance. On a different dataset the ranking can flip which is exactly why p is worth validating rather than assuming.

---

## 11. AI Relevance: Minkowski Distance in Machine Learning

Many machine learning libraries expose Minkowski distance directly as a configurable parameter rather than hardcoding Euclidean distance because the choice of p can be tuned like any other hyperparameter. The scikit-learn k-nearest neighbors implementation for instance accepts a parameter named p that defaults to 2 giving Euclidean distance but can be set to 1 for Manhattan distance or left as a general Minkowski order for experimentation.

This flexibility matters in practice because the best distance metric genuinely depends on the dataset. Research on high dimensional data such as the 2001 paper by Aggarwal Hinneburg and Keim found that lower p values like 1 keep nearest neighbour contrast better than Euclidean distance as dimensions grow. For dense learned embeddings cosine similarity or Euclidean distance on normalised vectors remains the usual default. Treating p as a tunable value and validating a small handful of choices like 1 2 and 3 against a held out set is a common lightweight tuning step in nearest neighbour based systems.

---

## 12. Worked Example: Comparing p Values on the Same Points

Take two points in three dimensional space: x equals (1 2 3) and y equals (4 6 3). Compute the Minkowski distance at several values of p to see concretely how the resulting number shifts as p increases.

The per-coordinate absolute differences are |1 minus 4| equals 3 |2 minus 6| equals 4 and |3 minus 3| equals 0. These three numbers 3 4 and 0 are what every value of p combines differently.

---

### 12.1 Computing Each Case by Hand

| p value | Computation | Result |
|---|---|---|
| p = 1 (Manhattan) | 3 + 4 + 0 | 7 |
| p = 2 (Euclidean) | sqrt(3^2 + 4^2 + 0^2) = sqrt(9 + 16 + 0) = sqrt(25) | 5 |
| p = 3 | (3^3 + 4^3 + 0^3)^(1/3) = (27 + 64)^(1/3) = 91^(1/3) | approximately 4.498 |
| p to infinity (Chebyshev) | max(3 4 0) | 4 |

Notice the distance value shrinks monotonically as p increases: 7 at p equals 1 down to 5 at p equals 2 down further to about 4.498 at p equals 3 and finally settling at exactly 4 the maximum single coordinate gap in the limit. This shrinking pattern is not a coincidence specific to these numbers; it holds generally because larger p values increasingly let the single largest coordinate gap dominate while shrinking the influence of every other smaller gap.

---

## 13. Common Mistakes

- Forgetting that p must be a positive number and that p equals 0 is undefined in this formula rather than meaning some trivial distance.
- Assuming increasing p always increases the resulting distance value when in fact the pattern is the opposite: distance shrinks or stays the same as p grows converging down toward the Chebyshev value.
- Computing the p to infinity case by literally plugging in a very large number like 1000 that causes floating point overflow instead of using the direct maximum formula.
- Using fractional p values below 1 without realizing the triangle inequality no longer strictly holds that can produce mathematically inconsistent comparisons.
- Confusing Minkowski distance defined between two individual points or vectors with Jaccard similarity that measures similarity between two sets rather than vectors covered in a separate lesson in this module.

---

## 14. Practice: Extend the Minkowski Function

Using the general minkowski_distance function from earlier in this lesson compute the distance between the points a = (0 0 0) and b = (3 4 12) at p equals 1 p equals 2 and p equals infinity and confirm by hand that the p equals 2 result matches the familiar 3-4-12 right triangle style calculation.

```python
import math

def minkowski_distance(x, y, p):
    if p == float('inf'):
        return max(abs(xi - yi) for xi, yi in zip(x, y))
    total = sum(abs(xi - yi) ** p for xi, yi in zip(x, y))
    return total ** (1 / p)

a = (0, 0, 0)
b = (3, 4, 12)

# TODO: print the Minkowski distance between a and b for p = 1, p = 2,
# and p = float('inf'), and verify the p = 2 result equals 13 by hand
# using sqrt(3^2 + 4^2 + 12^2)
```

As a check: the p equals 2 case should give exactly 13 since 3 squared plus 4 squared plus 12 squared equals 9 plus 16 plus 144 that is 169 and the square root of 169 is 13. Verify your p equals 1 and p equals infinity answers give 19 and 12 respectively before moving on.

---

## Key Takeaway

Minkowski distance is the single formula that unifies Manhattan distance Euclidean distance and Chebyshev distance as three points along a continuum controlled by one parameter p. Setting p equals 1 gives equal weight to every coordinate difference setting p equals 2 gives the familiar straight line distance and letting p grow toward infinity narrows all the way down to caring about only the single largest coordinate mismatch.

Recognizing this family relationship means that many algorithms exposing a Minkowski distance parameter such as k-nearest neighbors implementations are not offering some exotic new metric but simply letting you slide along a spectrum you already understand from the Geometry module choosing the point on that spectrum that best matches how your data should be compared.

