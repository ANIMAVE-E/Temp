# ADASYN

*AI Engineer › Machine Learning Fundamentals › Handling Imbalanced Data* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/adasyn

The previous lesson covered SMOTE generating synthetic examples fairly evenly across the minority class. This lesson covers ADASYN a refinement that focuses extra synthetic examples specifically on the hardest most confusing regions.

![Minority points in hard to learn regions receiving more synthetic samples than easier regions](../images/adasyn/1785841714412-769946065.png)

*This is exactly what ADASYN does: it generates more synthetic samples specifically where the minority class is hardest to learn.*

---

## 1. Introduction

### 1.1 What is it?

ADASYN short for Adaptive Synthetic Sampling generates more synthetic minority examples in regions where the minority class is hardest to distinguish from the majority class.

### 1.2 Why does it exist?

Not every minority example is equally hard to learn. ADASYN exists to focus extra synthetic effort exactly where a model struggles most.

### 1.3 Why should you learn it?

ADASYN shows a different idea from SMOTE: let the data decide where new points go. Learning its weighting rule also teaches you its main danger. Minority rows that sit deep inside the majority class are often noise and ADASYN gives exactly those rows the most synthetic points.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A tutor spends extra time on the specific topics a student struggles with most rather than spreading effort evenly across everything the student already understands well. ADASYN applies this same targeted focus to synthetic data generation.

### 2.2 Business problem

> 💡 **Business problem**
> 
> In a fraud dataset some fraudulent transactions look very similar to legitimate ones while others are obviously different. ADASYN generates more synthetic examples specifically around the confusing similar-looking cases.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a targeted approach like ADASYN a model might keep struggling with the same difficult ambiguous cases even after applying uniform over-sampling.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| ADASYN | Adaptive Synthetic Sampling. Proposed by He Bai Garcia and Li in 2008. It decides how many synthetic points each minority row gets |
| Hard-to-learn region | An area where minority and majority classes overlap or look similar |
| Majority share r | For one minority row the fraction of its K nearest neighbours in the full dataset that belong to the majority class |
| Density weight | r divided by the sum of r over all minority rows. The weights add up to 1 |
| G | Total number of synthetic points needed. With full balance it is majority count minus minority count |

### 3.2 Fundamental principles

For each minority row ADASYN looks at its K nearest neighbours among all rows and counts the share r that are majority. It normalises these shares into weights and gives row i about weight × G new points. Each new point is then made exactly like SMOTE by interpolating towards a random minority neighbour. A row with r = 0 gets no new points and a row with r = 1 gets the most.

![An easy minority point surrounded by minority getting fewer new synthetic points and a hard minority point surrounded by majority getting more new synthetic points](../images/adasyn/1785743264093-34426230.png)

*This targeted adaptive focus is exactly what separates ADASYN from the more evenly spread synthetic generation of SMOTE.*

### 3.3 Important components

- The neighbour search over the full dataset which measures how many majority rows surround each minority row.
- The adaptive weighting r divided by the sum of all r which sets how many synthetic points each minority row gets.
- The SMOTE style interpolation that actually creates each new point.
- Rounding of the per row counts which is why the final classes are close to equal but rarely exactly equal.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Compute G the number of synthetic points needed.
> - For each minority point find its K nearest neighbours in the full dataset and compute r the share that are majority.
> - Divide each r by the sum of all r to get a weight and give that point weight × G synthetic points rounded to a whole number.
> - Create each synthetic point by interpolating towards a random minority neighbour as SMOTE does.

### 4.2 Internal processing

![SMOTE giving equal focus everywhere and ADASYN giving extra focus to hard regions both options when choosing between the two methods](../images/adasyn/1785743265580-807913190.png)

*This is exactly the trade-off to consider when deciding between SMOTE and ADASYN for a specific dataset.*

### 4.3 Data flow

Minority class points are analyzed for local difficulty and synthetic examples are generated with extra density specifically in the harder more confusing regions.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers creating new training examples through synthetic generation. The next lesson covers a fundamentally different approach: adjusting how much each existing example matters called class weighting.

![This lesson covering creating new training examples with the next lesson covering adjusting how much each example matters](../images/adasyn/1785743266942-627882648.png)

*Having covered techniques that add new data the next lesson introduces an approach that changes nothing about the data itself.*

### 5.2 Component interaction

- ADASYN builds directly on the SMOTE interpolation from the previous lesson. Only the number of points per row changes.
- It must still be applied only to the training set after the split from the Train Validation Test Split lesson in Module 2.
- It depends on distances so features should be standardized as in Module 5.
- Class weighting covered in the next lesson offers an alternative that avoids modifying the dataset at all.

### 5.3 Scalability considerations

ADASYN requires additional density calculations beyond plain SMOTE adding some extra computational cost.

### 5.4 Where it fits in production

ADASYN is applied only during training. Production systems still receive and predict on the full naturally imbalanced distribution of real-world data.

---

## 6. Examples

### 6.1 Beginner example

This small example computes ADASYN weights by hand. Four fraud rows and ten legitimate rows are used with K = 3. Three fraud rows sit together in their own corner and one fraud row at (3, 3) sits inside a group of legitimate rows.

```python
import numpy as np
from sklearn.neighbors import NearestNeighbors

X = np.array([
    [1.0, 1.0], [1.2, 0.9], [0.9, 1.3],
    [3.0, 3.0],
    [5.0, 5.0], [5.2, 4.8], [4.9, 5.3], [5.1, 5.1], [3.2, 3.1], [2.8, 3.2], [3.1, 2.7],
    [6.0, 6.0], [5.5, 5.6], [4.6, 5.2],
])
y = np.array([1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0])

K = 3
G = (y == 0).sum() - (y == 1).sum()
minority = np.where(y == 1)[0]

nn = NearestNeighbors(n_neighbors=K + 1).fit(X)
_, idx = nn.kneighbors(X[minority])
majority_share = (y[idx[:, 1:]] == 0).sum(axis=1) / K
weights = majority_share / majority_share.sum()
per_point = np.rint(weights * G).astype(int)

print("synthetic points needed G =", G)
for i, r, n in zip(minority, majority_share, per_point):
    print(f"point {X[i]} majority share r={r:.2f} -> {n} new points")
```

Output:

```text
synthetic points needed G = 6
point [1. 1.] majority share r=0.33 -> 1 new points
point [1.2 0.9] majority share r=0.33 -> 1 new points
point [0.9 1.3] majority share r=0.33 -> 1 new points
point [3. 3.] majority share r=1.00 -> 3 new points
```

The row at (3, 3) gets half of all synthetic points because every neighbour is legitimate. If it is a real but rare kind of fraud this focus helps. If it is a mislabelled legitimate transaction ADASYN has just multiplied a labelling error three times. This is the main weakness of ADASYN.

### 6.2 Intermediate example

Compare SMOTE and ADASYN on the same scaled training data with overlapping classes. Both are written by hand here so you can see that the only difference is how the base rows are chosen.

```python
import numpy as np
from sklearn.datasets import make_classification
from sklearn.model_selection import train_test_split
from sklearn.neighbors import NearestNeighbors
from sklearn.preprocessing import StandardScaler
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import f1_score, precision_score, recall_score

X, y = make_classification(n_samples=6000, n_features=8, n_informative=5, n_redundant=0,
                           weights=[0.95, 0.05], flip_y=0.02, class_sep=0.8, random_state=3)
X_tr, X_te, y_tr, y_te = train_test_split(X, y, test_size=0.3, stratify=y, random_state=0)
scaler = StandardScaler().fit(X_tr)
X_tr, X_te = scaler.transform(X_tr), scaler.transform(X_te)

def interpolate(pos, base, rng, k=5):
    _, nbrs = NearestNeighbors(n_neighbors=k + 1).fit(pos).kneighbors(pos)
    j = nbrs[base, rng.integers(1, k + 1, size=len(base))]
    return pos[base] + rng.random((len(base), 1)) * (pos[j] - pos[base])

def smote(X, y, rng):
    pos = X[y == 1]
    G = (y == 0).sum() - len(pos)
    base = rng.integers(len(pos), size=G)
    return interpolate(pos, base, rng)

def adasyn(X, y, rng, K=5):
    pos = X[y == 1]
    G = (y == 0).sum() - len(pos)
    _, idx = NearestNeighbors(n_neighbors=K + 1).fit(X).kneighbors(pos)
    r = (y[idx[:, 1:]] == 0).sum(axis=1) / K
    g = np.rint(r / r.sum() * G).astype(int)
    base = np.repeat(np.arange(len(pos)), g)
    return interpolate(pos, base, rng)

rng = np.random.default_rng(0)
for name, method in [("SMOTE", smote), ("ADASYN", adasyn)]:
    new = method(X_tr, y_tr, rng)
    Xs = np.vstack([X_tr, new])
    ys = np.concatenate([y_tr, np.ones(len(new), dtype=int)])
    model = LogisticRegression(max_iter=1000).fit(Xs, ys)
    pred = model.predict(X_te)
    print(f"{name:7s} new={len(new):4d} recall={recall_score(y_te, pred):.3f} "
          f"precision={precision_score(y_te, pred):.3f} f1={f1_score(y_te, pred):.3f}")
```

Output:

```text
SMOTE   new=3696 recall=0.676 precision=0.121 f1=0.206
ADASYN  new=3720 recall=0.722 precision=0.119 f1=0.205
```

- ADASYN raised recall from 0.676 to 0.722 because more synthetic points were placed in the overlap where fraud was being missed.
- Precision and F1 stayed almost the same. Extra focus on the hard region also produced more false alarms there.
- ADASYN created 3,720 points instead of exactly 3,696 because each row's count is rounded. Libraries show the same small imbalance after resampling.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> ADASYN is usually tried when error analysis shows that a model misses minority cases that look like the majority. For example fraud that copies normal shopping patterns. Teams compare it with SMOTE and Borderline-SMOTE on a held out set and keep it only if recall in that overlap improves without too many false alarms.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is ADASYN with the imbalanced-learn library (pip install imbalanced-learn). Run it and you will see the minority class end up close to 950 but usually not exactly 950 because of the rounding explained above.

```python
import numpy as np
from sklearn.datasets import make_classification
from imblearn.over_sampling import ADASYN

X, y = make_classification(n_samples=1000, n_features=4, weights=[0.95, 0.05],
                           flip_y=0, class_sep=0.8, random_state=42)
print("before:", np.bincount(y))

adasyn = ADASYN(n_neighbors=5, random_state=42)
X_res, y_res = adasyn.fit_resample(X, y)

print("after: ", np.bincount(y_res))
```

### 7.2 Code explanation

- n_neighbors=5 is the K used both to measure the majority share and to pick interpolation partners.
- fit_resample returns the original rows followed by the synthetic minority rows.
- If no minority row has any majority neighbour every r is zero and imbalanced-learn raises an error that suggests using SMOTE instead.

### 7.3 Best coding practices

- Apply ADASYN only to the training set never to the validation or test set.
- Standardize features first and put the scaler ADASYN and the model in an imbalanced-learn pipeline.
- Look at which minority rows get the most synthetic points. If they look like mislabelled rows clean them first.
- Compare its results against plain SMOTE to confirm it actually improves performance for your specific dataset.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- imbalanced-learn providing the standard ADASYN implementation in Python.
- imbalanced-learn BorderlineSMOTE and SVMSMOTE which also focus on the class boundary but by a different rule.
- scikit-learn providing scaling and evaluation.

### 8.2 Frameworks

A plain scikit-learn Pipeline cannot hold ADASYN because samplers use fit_resample instead of transform. The imbalanced-learn Pipeline runs it only while fitting.

### 8.3 Tools

Classification reports with per-class precision and recall and precision recall curves help confirm whether ADASYN actually improved minority class detection.

### 8.4 When to use each

Use ADASYN when specific harder-to-learn minority regions exist that plain SMOTE does not address well enough. The next lesson covers Class Weighting an alternative that adjusts importance rather than data.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Focuses synthetic generation exactly where a model struggles most.
- Can outperform plain SMOTE on datasets with especially difficult overlapping regions.

### 9.2 Drawbacks

- Sensitive to noise. Minority rows surrounded by majority rows are often mislabelled and ADASYN gives them the most synthetic points.
- A little more expensive than SMOTE because it searches neighbours in the full dataset not just the minority class.
- Fails with an error when the minority class has no majority neighbours at all.

### 9.3 Trade-offs

ADASYN offers smarter more targeted synthetic generation than SMOTE. But it trades away some simplicity and adds computational overhead.

### 9.4 Common mistakes

- Assuming ADASYN always outperforms SMOTE without actually testing both on the specific dataset.
- Running ADASYN on noisy labels without cleaning them first.
- Applying ADASYN to the test set that corrupts the honest evaluation of real-world performance.

---

## 10. Best Practices

### 10.1 Industry standards

Always compare ADASYN against plain SMOTE before choosing one over the other for a specific problem.

### 10.2 Optimization techniques

Scale features appropriately before applying ADASYN since it relies on distance-based neighbor calculations just like SMOTE.

### 10.3 Performance recommendations

Use precision recall and F1 score rather than plain accuracy to judge the effect of ADASYN. Check recall separately on the hard overlapping cases since that is where ADASYN is meant to help.

---

## 11. Real Company Usage

### 11.1 The original paper

Haibo He Yang Bai Edwardo Garcia and Shutao Li introduced ADASYN at the IEEE International Joint Conference on Neural Networks in 2008.

### 11.2 imbalanced-learn

imbalanced-learn includes ADASYN next to SMOTE and its variants so it can be swapped into the same pipeline with one line.

### 11.3 Fraud research

Academic studies on public fraud datasets such as the ULB credit card data regularly test ADASYN against SMOTE. Results vary by dataset which is why both are compared rather than one being assumed better.

### 11.4 Medical prediction

Medical studies with rare outcomes often compare SMOTE and ADASYN because minority cases are few and costly to collect.

### 11.5 Network intrusion detection

Intrusion detection benchmarks such as NSL-KDD contain very rare attack types. Several published papers on them use ADASYN to add examples of attacks that resemble normal traffic.

### 11.6 Boundary focused alternatives

Borderline-SMOTE from 2005 and SVMSMOTE share the same goal of focusing on hard regions. In practice teams test all three and pick by validation results.

### 11.7 Production architecture

Production training pipelines apply ADASYN only during the training stage while evaluation and live prediction still use the natural real-world class distribution.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Apply ADASYN to a real imbalanced dataset and compare model performance against SMOTE.

### 12.2 Step-by-step implementation

1. Load a dataset with a significant class imbalance and overlapping regions.
2. Apply SMOTE and train a model.
3. Apply ADASYN and train another model.
4. Compare per-class performance metrics between the two approaches.

### 12.3 Production-ready approach

A production-ready approach applies ADASYN exclusively within the training pipeline keeping evaluation and production data in their natural imbalanced state.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is applying ADASYN to unscaled features causing its neighbor and density calculations to behave unexpectedly.

### 13.2 Debugging techniques

If ADASYN produces strange results check whether the input features were properly scaled beforehand just as with SMOTE.

### 13.3 Monitoring

Monitor real-world class distribution in production since it should reflect natural imbalance not the artificially balanced training set.

### 13.4 Logging

Log the exact ADASYN configuration used during training for easier debugging later.

### 13.5 Security

ADASYN puts the most synthetic points around minority rows that look like the majority. An attacker who can inject a few fake fraud labels into legitimate looking data can therefore have them multiplied. Audit labels in the minority class before resampling.

### 13.6 Cost optimization

ADASYN adds more computational overhead than plain SMOTE worth weighing against its potential performance benefit for a specific dataset.

---

## 14. Summary

### 14.1 Key takeaways

- ADASYN generates more synthetic examples around minority rows that have many majority neighbours.
- It uses the same interpolation as SMOTE and only changes how many points each row gets.
- It can help on overlapping data but it also amplifies noisy or mislabelled minority rows.

### 14.2 Important points to remember

- Always compare ADASYN against plain SMOTE for a specific dataset.
- Scale features before applying ADASYN.
- Apply ADASYN strictly during training.

### 14.3 Quick revision

ADASYN generates extra synthetic minority examples specifically in harder more confusing regions building on the core idea behind SMOTE. The next lesson covers Class Weighting an alternative approach that adjusts importance rather than the data itself.

