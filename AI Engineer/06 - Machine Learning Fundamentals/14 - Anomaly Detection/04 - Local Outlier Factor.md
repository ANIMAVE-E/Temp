# Local Outlier Factor

*AI Engineer › Machine Learning Fundamentals › Anomaly Detection* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/local-outlier-factor

The previous lesson covered One-Class SVM which learns one global boundary. This lesson covers Local Outlier Factor which compares each point with its own local neighbourhood.

![A point's density compared to its local neighbors with much lower density signaling an outlier](../images/local-outlier-factor/1785842133269-590375046.png)

*This is exactly what local outlier factor measures: how a point's density compares to the density of its immediate neighbors.*

---

## 1. Introduction

### 1.1 What is it?

Local Outlier Factor or LOF flags a point when the area around it is much less crowded than the areas around its nearest neighbours. It was introduced by Breunig and Kriegel and Ng and Sander at SIGMOD 2000.

The result is a ratio. An LOF score close to 1 means the point is about as crowded as its neighbours. A score well above 1 such as 2 or 5 means its neighbours live in a much denser area than it does so it stands out locally. scikit-learn's default cutoff in contamination="auto" mode is an LOF of 1.5.

### 1.2 Why does it exist?

Real data often has clusters of very different density. One global rule such as a distance threshold either flags the whole sparse cluster or misses a point that sits just outside a tight cluster. LOF solves this by judging each point against its own surroundings.

### 1.3 Why should you learn it?

LOF is the standard example of a local anomaly detector. It reuses the nearest neighbour ideas from KNN and its score is easy to read. Knowing it also helps you decide when a global method like Isolation Forest is enough.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Standing 5 metres from the next person is normal in an open field in a village but very odd inside a packed Mumbai local train. LOF judges distance relative to how packed the surroundings are in exactly this way.

### 2.2 Business problem

> 💡 **Business problem**
> 
> An e-commerce company has a dense cluster of everyday shoppers and a sparse cluster of bulk business buyers. A global rule keeps flagging normal business buyers because their cluster is spread out. LOF compares each business buyer with other business buyers and each everyday shopper with other everyday shoppers.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a local method teams with mixed density data must choose between missing anomalies near dense clusters and flagging large parts of sparse clusters.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| k (n_neighbors) | How many nearest neighbours define a point's neighbourhood. scikit-learn's default is 20 |
| k-distance | The distance from a point to its k-th nearest neighbour |
| Reachability distance | reach-dist(p, o) = max(k-distance(o), d(p, o)) which smooths out tiny distances inside dense clusters |
| Local reachability density (lrd) | 1 divided by the average reachability distance from a point to its k neighbours |
| LOF score | The average lrd of the neighbours divided by the point's own lrd |

### 3.2 Fundamental principles

LOF first measures how dense the neighbourhood of every point is. It then divides the average density of a point's neighbours by the point's own density. If the neighbours are much denser than the point the ratio is large and the point is a local outlier.

![A point in a dense neighborhood and a point in a sparse neighborhood nearby with comparing local density making the sparse point look anomalous](../images/local-outlier-factor/1785749359791-346773028.png)

*This local relative comparison is exactly what separates LOF from every global anomaly detection technique covered earlier in this module.*

### 3.3 Important components

- The number of neighbours k which is the main setting.
- The local reachability density of each point.
- The LOF score which compares that density with the neighbours' densities.
- A cutoff from contamination or the default LOF of 1.5 that turns scores into labels.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Scale the features because LOF uses distances.
> - For each point find its k nearest neighbours.
> - Compute each point's local reachability density from reachability distances.
> - Divide the neighbours' average density by the point's own density to get LOF.
> - Flag points whose LOF is above the cutoff.

### 4.2 Internal processing

![Global methods applying one rule for the whole dataset and LOF comparing only within local neighborhoods handling clusters of different densities](../images/local-outlier-factor/1785749361375-418614315.png)

*This locally sensitive comparison is exactly why LOF handles datasets with clusters of varying density so much better than global methods.*

### 4.3 Data flow

Scaled rows go through a nearest neighbour search. Densities are computed for every point and turned into ratios. scikit-learn stores the result as negative_outlier_factor_ which is minus the LOF so lower means more abnormal.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers a local density method. The next lesson covers Elliptic Envelope which fits one global ellipse to data that is roughly Gaussian.

![This lesson covering density-based locally sensitive with the next lesson covering shape-based globally fitted](../images/local-outlier-factor/1785749363190-429376765.png)

*Having covered a locally focused approach the final lesson of this module returns to a global shape-based technique.*

### 5.2 Component interaction

- LOF uses the same nearest neighbour search as KNN from Module 11.
- It is local where Isolation Forest and One-Class SVM are global.
- Elliptic Envelope in the next lesson takes a global shape based approach again.

### 5.3 Scalability considerations

LOF needs the k nearest neighbours of every point. With tree based indexes this works well up to hundreds of thousands of rows in a few dimensions but it slows down in high dimensions where nearest neighbour search becomes expensive and distances become less meaningful.

### 5.4 Where it fits in production

Production systems use LOF when data has clusters of different density and the data set is of moderate size. It is common in exploratory analysis and offline audits.

---

## 6. Examples

### 6.1 Beginner example

Apply LOF to two clusters of different spread and one point that sits a little outside the tight cluster.

```python
import pandas as pd
from sklearn.neighbors import LocalOutlierFactor
from sklearn.preprocessing import StandardScaler

data = pd.DataFrame({
    "feature_1": [1.0, 1.1, 1.2, 0.9, 1.05, 8, 9, 10, 8.5, 9.5, 2.2],
    "feature_2": [1.0, 1.2, 0.9, 1.1, 1.05, 8, 9.5, 8.5, 10, 9, 2.2],
})

scaled = StandardScaler().fit_transform(data)
model = LocalOutlierFactor(n_neighbors=4, contamination=0.1)
data["label"] = model.fit_predict(scaled)
data["lof_score"] = (-model.negative_outlier_factor_).round(2)
print(data.to_string(index=False))
```

Output:

```text
 feature_1  feature_2  label  lof_score
      1.00       1.00      1       1.08
      1.10       1.20      1       0.98
      1.20       0.90      1       0.93
      0.90       1.10      1       0.93
      1.05       1.05      1       1.09
      8.00       8.00      1       0.99
      9.00       9.50      1       1.03
     10.00       8.50      1       0.98
      8.50      10.00      1       0.98
      9.50       9.00      1       1.03
      2.20       2.20     -1       5.41
```

Every point in both clusters has an LOF close to 1 even though the second cluster is far more spread out. The point at (2.2, 2.2) is only about 1.6 units from the centre of the tight cluster yet its LOF is 5.41 because its neighbours are packed much more closely than it is.

### 6.2 Intermediate example

Compare LOF and Isolation Forest on a dense cluster and a sparse cluster with one point sitting just outside the dense cluster.

```python
import numpy as np
from sklearn.ensemble import IsolationForest
from sklearn.neighbors import LocalOutlierFactor

rng = np.random.default_rng(3)
dense = rng.normal([0, 0], 0.3, size=(200, 2))
sparse = rng.normal([10, 10], 3.0, size=(200, 2))
local_outlier = np.array([[1.2, 1.2]])
X = np.vstack([dense, sparse, local_outlier])

lof = LocalOutlierFactor(n_neighbors=20, contamination=0.02)
lof_labels = lof.fit_predict(X)

iforest = IsolationForest(contamination=0.02, random_state=0)
if_labels = iforest.fit_predict(X)

print("LOF flags the point near the dense cluster:", lof_labels[-1] == -1)
print("Isolation Forest flags it:", if_labels[-1] == -1)
print("LOF flags inside the sparse cluster:", int((lof_labels[200:400] == -1).sum()))
print("Isolation Forest flags inside the sparse cluster:", int((if_labels[200:400] == -1).sum()))
```

Output:

```text
LOF flags the point near the dense cluster: True
Isolation Forest flags it: False
LOF flags inside the sparse cluster: 3
Isolation Forest flags inside the sparse cluster: 8
```

The point at (1.2, 1.2) is far from the dense cluster by its own standards but close in absolute terms. LOF catches it while Isolation Forest does not. Isolation Forest also spends more of its flags on edge points of the sparse cluster because those are easy to isolate globally.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Network and server monitoring data has very different densities across times and services. Night traffic is thin and daytime traffic is dense. Local methods like LOF are used in research and practice to flag windows that are odd for their own context rather than for the whole day.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that fits LOF in novelty mode on historical traffic and then scores new time windows.

```python
import numpy as np
from sklearn.neighbors import LocalOutlierFactor
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

rng = np.random.default_rng(5)
weekday_traffic = rng.normal([500, 40], [30, 4], size=(300, 2))
night_traffic = rng.normal([60, 5], [15, 2], size=(300, 2))
history = np.vstack([weekday_traffic, night_traffic])

detector = make_pipeline(
    StandardScaler(),
    LocalOutlierFactor(n_neighbors=20, novelty=True, contamination=0.01),
)
detector.fit(history)

new_windows = np.array([
    [510, 41],
    [55, 6],
    [280, 22],
    [60, 30],
])
labels = detector.predict(new_windows)
scores = detector.score_samples(new_windows)

for window, label, score in zip(new_windows, labels, scores):
    status = "ANOMALY" if label == -1 else "normal"
    print(f"requests={window[0]:>4} errors={window[1]:>3}  LOF={-score:5.2f}  {status}")
```

Output:

```text
requests= 510 errors= 41  LOF= 0.99  normal
requests=  55 errors=  6  LOF= 1.01  normal
requests= 280 errors= 22  LOF= 6.37  ANOMALY
requests=  60 errors= 30  LOF=13.59  ANOMALY
```

### 7.2 Code explanation

- The history has two very different regimes: busy weekday traffic and thin night traffic.
- novelty=True lets the fitted model score new data with predict and score_samples. Without it LOF only offers fit_predict on the training data itself.
- The first two windows match one of the regimes and get LOF close to 1.
- The third window sits between the regimes and the fourth has night level requests with weekday level errors. Both get large LOF values and are flagged.

### 7.3 Best coding practices

- Scale features inside a Pipeline so training and scoring use the same scaling.
- Use novelty=True when you need to score new data and fit_predict when you only want outliers in the training set.
- Start with n_neighbors=20 and try values between 10 and 50. It should be larger than the smallest cluster you consider normal.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn: LocalOutlierFactor with fit_predict for outlier detection and novelty=True for new data.
- scikit-learn: StandardScaler and Pipeline for preprocessing.
- PyOD: LOF and related local methods such as COF and LoOP with a common interface.
- ELKI: a Java toolkit from the research group behind LOF with many local outlier methods.

### 8.2 Frameworks

scikit-learn Pipelines can bundle scaling and LocalOutlierFactor with novelty=True so the saved model scores new data correctly.

### 8.3 Tools

For two features colour each point by its LOF score. Points with LOF well above 1 should sit visibly apart from their own cluster.

### 8.4 When to use each

Use LOF when clusters differ in density and anomalies are local. The next lesson covers Elliptic Envelope which fits one global ellipse.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Handles clusters of different density.
- Gives an easy to read ratio where 1 means normal for its area.
- Needs no labels and no assumption about the overall shape of the data.

### 9.2 Drawbacks

- Slow on very large or high dimensional data because of nearest neighbour search.
- Results depend on n_neighbors.
- LOF values are relative so a score of 2 in one data set is not the same as 2 in another.
- A group of anomalies larger than k can look normal to each other.

### 9.3 Trade-offs

LOF handles varying density well but trades away speed and the simple one rule view of global methods.

### 9.4 Common mistakes

- Using fit_predict on training data and then expecting to score new data with the same model. That needs novelty=True.
- Calling predict on the training data with novelty=True. Training points count themselves as neighbours so their scores are biased.
- Choosing n_neighbors smaller than the size of small anomaly groups.

---

## 10. Best Practices

### 10.1 Industry standards

Scale features and remove irrelevant ones. Distances in LOF are only as good as the features they are built on.

### 10.2 Optimization techniques

Run LOF for several k values and keep points that are flagged across most of them. The original paper suggests looking at the maximum LOF over a range of k.

### 10.3 Performance recommendations

For high dimensional data reduce dimensions first with PCA from Module 9 or use Isolation Forest.

---

## 11. Real Company Usage

### 11.1 Research origin

Markus Breunig and Hans-Peter Kriegel and Raymond Ng and Jörg Sander introduced LOF in LOF: Identifying Density-Based Local Outliers at SIGMOD 2000.

### 11.2 Security and monitoring

LOF is a common baseline in research on network intrusion detection and system monitoring because traffic density varies so much over time.

### 11.3 Open source tooling

scikit-learn and PyOD and ELKI all provide LOF implementations.

### 11.4 Production architecture

A typical setup fits LOF in novelty mode on a clean reference window and scores new batches every hour. Flags go to an analyst together with the nearest normal neighbours so the analyst can see what the point was compared against.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Apply LOF to a dataset with clusters of different density and compare it with Isolation Forest.

### 12.2 Step-by-step implementation

1. Load or create a dataset with clusters of clearly different density.
2. Scale the features.
3. Run LOF with n_neighbors of 10 and 20 and 40 and note which points are flagged by all three.
4. Run Isolation Forest on the same data with the same contamination.
5. Plot both sets of flags and explain the differences.

### 12.3 Production-ready approach

A production ready approach fits LOF with novelty=True on a clean reference set and saves the scaler and k and the cutoff with the model.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is a model that flags nothing. With very few rows or a small k neighbourhoods can span two clusters and even an obvious outlier gets an LOF near 1. Check the scores and not just the labels.

### 13.2 Debugging techniques

If results look wrong print the LOF scores with -model.negative_outlier_factor_ and inspect the top ten. Check scaling and try a larger n_neighbors.

### 13.3 Monitoring

Monitor the share of flagged points and the median LOF over time. A rising median means the reference data no longer represents normal behaviour.

### 13.4 Logging

Log k and the cutoff and the reference data window for every model version.

### 13.5 Security

A coordinated group of bad actors that behaves alike forms its own small dense cluster and can look normal to LOF. Use k larger than the group sizes you worry about and combine LOF with other signals.

### 13.6 Cost optimization

Use approximate nearest neighbour search or a subsample of the reference data when the data grows large.

---

## 14. Summary

### 14.1 Key takeaways

- LOF compares a point's local density with that of its neighbours.
- LOF near 1 is normal and well above 1 is a local outlier.
- It handles clusters of different density.
- Use novelty=True to score new data.

### 14.2 Important points to remember

- Scale features first.
- Try several n_neighbors values.
- Check the scores and not only the labels.

### 14.3 Quick revision

Local Outlier Factor flags points whose neighbourhood is much sparser than their neighbours' neighbourhoods. This lets it handle clusters of different density. The next lesson covers Elliptic Envelope which fits one global ellipse.

