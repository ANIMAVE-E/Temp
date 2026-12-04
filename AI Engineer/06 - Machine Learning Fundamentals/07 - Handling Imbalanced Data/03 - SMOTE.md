# SMOTE

*AI Engineer › Machine Learning Fundamentals › Handling Imbalanced Data* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/smote

The previous lesson covered over-sampling through simple exact duplication. This lesson covers SMOTE a smarter approach that creates brand new synthetic examples instead of just copying existing ones.

![Existing minority points used to generate new synthetic points between them](../images/smote/1785841712844-510645975.png)

*This is exactly what SMOTE does: it creates new synthetic minority examples by interpolating between existing ones.*

---

## 1. Introduction

### 1.1 What is it?

SMOTE short for Synthetic Minority Over-sampling Technique creates new synthetic minority class examples by combining existing minority points that are close to each other.

### 1.2 Why does it exist?

Simple over-sampling just copies existing rows that can lead to overfitting. SMOTE creates genuinely new examples instead reducing that risk.

### 1.3 Why should you learn it?

SMOTE is the best known resampling method for imbalanced tabular data and it comes up often in interviews. Knowing exactly how it creates points also tells you when it will fail. It works badly on categorical columns on unscaled features and on noisy data where classes overlap.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Mixing two similar paint colors creates a brand new related shade rather than just having two cans of the exact same color. SMOTE creates new minority examples in a similar way blending existing similar points together.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A fraud detection dataset has only fifty fraud examples. Instead of copying them exactly SMOTE generates new slightly different synthetic fraud examples based on the patterns among the real ones.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without SMOTE teams facing a small minority class would be stuck choosing between exact duplication risking overfitting or discarding majority data through under-sampling.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| SMOTE | Synthetic Minority Over-sampling Technique. It generates new minority examples between existing ones. It was introduced by Chawla Bowyer Hall and Kegelmeyer in 2002 |
| Nearest neighbours | The minority class points closest to a given minority point measured by Euclidean distance |
| k_neighbors | How many nearest minority neighbours each point can be paired with. The default in imbalanced-learn is 5 |
| Interpolation | Picking a point on the straight line between two real points |
| Synthetic example | A brand new data point created by interpolation. It is not a copy of any real row |

### 3.2 Fundamental principles

For a minority point x and one of its minority neighbours x_nn SMOTE picks a random number λ between 0 and 1 and creates x_new = x + λ × (x_nn − x). With λ = 0.3 the new point sits 30 percent of the way from x towards x_nn. Example: x = (1.0, 2.0) and x_nn = (2.0, 2.4) give x_new = (1.3, 2.12). Every synthetic point lies on a line segment between two real minority points.

![Picking a minority class point finding its nearest minority neighbors and creating a new point between them](../images/smote/1785743177432-170515712.png)

*This three-step process is exactly how SMOTE generates each new synthetic example.*

### 3.3 Important components

- The nearest neighbour search finding similar existing minority points. It runs only inside the minority class.
- The interpolation step creating a new point between two real ones using a random λ between 0 and 1.
- The number of neighbours k. A small k keeps new points close to real ones while a large k spreads them wider and can push them into majority territory.
- The sampling_strategy that decides how many synthetic points are needed. By default the minority class is grown to the size of the majority class.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Select a minority class point at random.
> - Find its nearest neighbors also from the minority class.
> - Pick one of those neighbors and create a new point somewhere between them.
> - Repeat this process until the desired balance is reached.

### 4.2 Internal processing

![Simple duplication creating exact copies of real points versus SMOTE creating brand new synthetic points](../images/smote/1785743178949-886286634.png)

*This is exactly the key improvement SMOTE offers over the simple duplication covered in the previous lesson.*

### 4.3 Data flow

Existing minority class points are combined mathematically to produce brand new synthetic points expanding the minority class without exact repetition.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers even synthetic generation across the minority class. The next lesson covers a refinement that focuses more synthetic points exactly where they matter most called ADASYN.

![This lesson covering even synthetic generation everywhere with the next lesson covering more synthetic points where it matters most](../images/smote/1785743180426-576226992.png)

*SMOTE spreads new points fairly evenly. The next lesson introduces a technique that focuses extra effort on the hardest cases.*

### 5.2 Component interaction

- SMOTE directly improves on the overfitting weakness of the simple over-sampling covered in the previous lesson.
- It must still be applied only to the training set after the split from the Train Validation Test Split lesson in Module 2. Synthetic points built from a validation row would leak that row into training.
- Because it uses distances it depends on the feature scaling from Module 5. Standardize first.
- ADASYN covered in the next lesson builds directly on the core idea introduced by SMOTE.

### 5.3 Scalability considerations

SMOTE requires a nearest neighbor search adding more computational cost than simple duplication though it remains practical for most real datasets.

### 5.4 Where it fits in production

SMOTE is applied only during training. Production systems still receive and predict on the full naturally imbalanced distribution of real-world data.

---

## 6. Examples

### 6.1 Beginner example

Here is SMOTE written by hand with NumPy and scikit-learn's NearestNeighbors so you can see every step. Five real minority points produce four synthetic ones.

```python
import numpy as np
from sklearn.neighbors import NearestNeighbors

minority = np.array([[1.0, 2.0], [1.5, 1.8], [2.0, 2.4], [1.2, 2.6], [1.8, 1.5]])

def smote(points, n_new, k=3, seed=42):
    rng = np.random.default_rng(seed)
    nn = NearestNeighbors(n_neighbors=k + 1).fit(points)
    _, neighbours = nn.kneighbors(points)
    new_points = []
    for _ in range(n_new):
        i = rng.integers(len(points))
        j = rng.choice(neighbours[i][1:])
        gap = rng.random()
        new_points.append(points[i] + gap * (points[j] - points[i]))
    return np.array(new_points)

synthetic = smote(minority, n_new=4)
print(synthetic.round(2))
print("inside the box of real points:",
      bool((synthetic.min(axis=0) >= minority.min(axis=0)).all() and
           (synthetic.max(axis=0) <= minority.max(axis=0)).all()))
```

Output:

```text
[[1.35 1.78]
 [1.86 1.77]
 [1.79 1.51]
 [1.44 1.97]]
inside the box of real points: True
```

Each row is a new point between a real point and one of its three nearest minority neighbours. None of them is a copy and all of them stay inside the area already covered by real fraud rows. That is both SMOTE's strength and its limit: it never invents a new kind of fraud.

### 6.2 Intermediate example

Compare no resampling random over-sampling and SMOTE on the same scaled training data. The test set keeps its natural 4 percent minority rate.

```python
import numpy as np
from sklearn.datasets import make_classification
from sklearn.model_selection import train_test_split
from sklearn.neighbors import NearestNeighbors
from sklearn.preprocessing import StandardScaler
from sklearn.tree import DecisionTreeClassifier
from sklearn.metrics import f1_score, precision_score, recall_score

X, y = make_classification(n_samples=6000, n_features=8, n_informative=5, n_redundant=0,
                           weights=[0.96, 0.04], flip_y=0.01, class_sep=1.0, random_state=7)
X_tr, X_te, y_tr, y_te = train_test_split(X, y, test_size=0.3, stratify=y, random_state=0)

scaler = StandardScaler().fit(X_tr)
X_tr, X_te = scaler.transform(X_tr), scaler.transform(X_te)

def random_oversample(X, y, rng):
    pos = X[y == 1]
    extra = pos[rng.integers(len(pos), size=(y == 0).sum() - len(pos))]
    return np.vstack([X, extra]), np.concatenate([y, np.ones(len(extra), dtype=int)])

def smote(X, y, rng, k=5):
    pos = X[y == 1]
    _, nbrs = NearestNeighbors(n_neighbors=k + 1).fit(pos).kneighbors(pos)
    n_new = (y == 0).sum() - len(pos)
    i = rng.integers(len(pos), size=n_new)
    j = nbrs[i, rng.integers(1, k + 1, size=n_new)]
    gap = rng.random((n_new, 1))
    extra = pos[i] + gap * (pos[j] - pos[i])
    return np.vstack([X, extra]), np.concatenate([y, np.ones(n_new, dtype=int)])

rng = np.random.default_rng(0)
datasets = {
    "no resampling": (X_tr, y_tr),
    "random over-sampling": random_oversample(X_tr, y_tr, rng),
    "SMOTE": smote(X_tr, y_tr, rng),
}
for name, (Xs, ys) in datasets.items():
    model = DecisionTreeClassifier(min_samples_leaf=5, random_state=0).fit(Xs, ys)
    pred = model.predict(X_te)
    print(f"{name:21s} rows={len(ys):5d} recall={recall_score(y_te, pred):.3f} "
          f"precision={precision_score(y_te, pred):.3f} f1={f1_score(y_te, pred):.3f}")
```

Output:

```text
no resampling         rows= 4200 recall=0.590 precision=0.708 f1=0.643
random over-sampling  rows= 8038 recall=0.590 precision=0.511 f1=0.548
SMOTE                 rows= 8038 recall=0.628 precision=0.398 f1=0.488
```

- SMOTE gave the highest recall at 0.628. It spread the minority region so the tree flagged more real fraud.
- It also gave the lowest precision at 0.398 and the lowest F1 score. Many synthetic points landed where legitimate rows also live so the tree raised more false alarms.
- This is a common real result. SMOTE is not a guaranteed improvement. It moves the trade-off between recall and precision and you must check that on untouched test data before you trust it.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> The ULB credit card fraud dataset on Kaggle with 492 frauds in 284,807 transactions is the classic place where SMOTE is tried. Published comparisons on such data show that SMOTE often raises recall but that well tuned gradient boosting with class weights or a tuned threshold can match it. Teams therefore treat SMOTE as one option to test rather than a default.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is the same idea with the imbalanced-learn library (pip install imbalanced-learn). make_classification with weights=[0.95, 0.05] and flip_y=0 creates exactly 950 majority and 50 minority rows.

```python
import numpy as np
from sklearn.datasets import make_classification
from imblearn.over_sampling import SMOTE

X, y = make_classification(n_samples=1000, n_features=4, weights=[0.95, 0.05],
                           flip_y=0, random_state=42)
print("before:", np.bincount(y))

smote = SMOTE(k_neighbors=5, random_state=42)
X_res, y_res = smote.fit_resample(X, y)

print("after: ", np.bincount(y_res))
print("new synthetic rows:", len(X_res) - len(X))
```

Output:

```text
before: [950  50]
after:  [950 950]
new synthetic rows: 900
```

In a real project put scaling SMOTE and the model in one imbalanced-learn pipeline. During cross validation the scaler is fitted and SMOTE is applied on each training fold only so every validation fold stays real and imbalanced.

```python
from sklearn.datasets import make_classification
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import StratifiedKFold, cross_validate
from sklearn.preprocessing import StandardScaler
from imblearn.over_sampling import SMOTE
from imblearn.pipeline import make_pipeline

X, y = make_classification(n_samples=5000, n_features=10, weights=[0.97, 0.03],
                           flip_y=0.01, random_state=0)

pipeline = make_pipeline(
    StandardScaler(),
    SMOTE(k_neighbors=5, random_state=42),
    LogisticRegression(max_iter=1000),
)

cv = StratifiedKFold(n_splits=5, shuffle=True, random_state=0)
scores = cross_validate(pipeline, X, y, cv=cv, scoring=["recall", "precision", "average_precision"])
for metric in ["test_recall", "test_precision", "test_average_precision"]:
    print(metric, round(scores[metric].mean(), 3))
```

### 7.2 Code explanation

- SMOTE finds the 5 nearest minority neighbours of each minority row and generates new points between them until the classes are equal.
- fit_resample returns the original rows followed by the 900 synthetic minority rows.
- In the pipeline StandardScaler runs before SMOTE so that distances treat every feature fairly.
- average_precision is the area under the precision recall curve. It is a good single number for imbalanced problems because it ignores the huge number of easy true negatives.

### 7.3 Best coding practices

- Apply SMOTE only to the training set never to the validation or test set.
- Scale features before SMOTE since it relies on distance calculations.
- Use SMOTENC when some columns are categorical and SMOTEN when all columns are categorical. Plain SMOTE would invent meaningless values such as city 2.6.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- imbalanced-learn providing SMOTE and its variants: BorderlineSMOTE SVMSMOTE KMeansSMOTE SMOTENC for mixed data and SMOTEN for categorical data.
- imbalanced-learn combined methods SMOTETomek and SMOTEENN which add synthetic points and then clean noisy points near the class boundary.
- scikit-learn providing scaling cross validation and evaluation.

### 8.2 Frameworks

A plain scikit-learn Pipeline cannot hold SMOTE because samplers use fit_resample instead of transform. The imbalanced-learn Pipeline runs SMOTE only while fitting and skips it while predicting.

### 8.3 Tools

Classification reports with per-class precision and recall and precision recall curves help confirm whether SMOTE actually improved minority class detection.

### 8.4 When to use each

Use SMOTE when simple duplication risks overfitting and genuinely new synthetic examples would help more. The next lesson covers ADASYN a refinement that focuses on the hardest cases.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Creates genuinely new varied examples rather than exact duplicates.
- Reduces the overfitting risk associated with simple duplication.

### 9.2 Drawbacks

- Requires meaningful well-scaled numeric features for its distance calculations to make sense.
- Generates points in overlapping or noisy regions and can amplify a mislabelled minority row because new points are built around it.
- Works poorly in very high dimensional sparse data such as text features where nearest neighbours are not meaningful.
- Cannot create patterns outside the area already covered by real minority rows.

### 9.3 Trade-offs

SMOTE reduces overfitting risk compared to simple duplication. But it trades away some simplicity requiring properly scaled features and careful tuning.

### 9.4 Common mistakes

- Applying SMOTE to unscaled features distorting its distance-based calculations.
- Running SMOTE on the full dataset before the split or before cross validation.
- Using plain SMOTE on one-hot or label encoded categorical columns.

---

## 10. Best Practices

### 10.1 Industry standards

Scale features appropriately before applying SMOTE since it relies directly on distance calculations.

### 10.2 Optimization techniques

Tune k_neighbors and sampling_strategy. A partial ratio such as 0.3 often works better than full balance. Try BorderlineSMOTE or SMOTETomek when classes overlap.

### 10.3 Performance recommendations

Compare SMOTE against no resampling random over-sampling class weights and threshold tuning. With strong models such as gradient boosting class weights often do as well with less effort.

---

## 11. Real Company Usage

### 11.1 The original paper

Chawla Bowyer Hall and Kegelmeyer published SMOTE in the Journal of Artificial Intelligence Research in 2002. It is one of the most cited papers on imbalanced learning.

### 11.2 Borderline-SMOTE

Han Wang and Mao proposed Borderline-SMOTE in 2005. It only creates points from minority rows near the class boundary where mistakes happen.

### 11.3 SMOTE with cleaning

Batista Prati and Monard studied SMOTE followed by Tomek links or Edited Nearest Neighbours cleaning in 2004. imbalanced-learn provides these as SMOTETomek and SMOTEENN.

### 11.4 Mixed data

Real business tables mix numbers and categories. SMOTENC from the same 2002 paper handles this by interpolating numeric columns and taking the most common category among the neighbours.

### 11.5 Fraud benchmarks

The ULB credit card fraud dataset is the standard public test bed where SMOTE is compared with under-sampling class weights and threshold tuning.

### 11.6 Recent evaluations

The 2022 study To SMOTE or not to SMOTE by Elor and Averbuch-Elor found that with strong classifiers such as gradient boosting resampling rarely beat a well tuned model with a tuned decision threshold.

### 11.7 Production architecture

Production training pipelines apply SMOTE only during the training stage while evaluation and live prediction still use the natural real-world class distribution.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Apply SMOTE to a real imbalanced dataset and compare model performance against simple over-sampling.

### 12.2 Step-by-step implementation

1. Load a dataset with a significant class imbalance.
2. Scale the numeric features appropriately.
3. Apply SMOTE and retrain the model.
4. Compare per-class performance metrics against a simple over-sampled version.

### 12.3 Production-ready approach

A production-ready approach applies SMOTE exclusively within the training pipeline keeping evaluation and production data in their natural imbalanced state.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is applying SMOTE to unscaled features causing its nearest neighbor calculations to behave unexpectedly.

### 13.2 Debugging techniques

If SMOTE produces strange synthetic examples check whether the input features were properly scaled beforehand.

### 13.3 Monitoring

Monitor real-world class distribution in production since it should reflect natural imbalance not the artificially balanced training set.

### 13.4 Logging

Log the exact SMOTE configuration including the number of neighbors used for easier debugging later.

### 13.5 Security

SMOTE builds many new points around each real minority row. A single mislabelled or deliberately poisoned fraud row therefore spreads into many synthetic rows. Review minority labels before resampling and never share synthetic rows as if they were real customer records.

### 13.6 Cost optimization

SMOTE adds some computational overhead from its nearest neighbor search but remains practical for most real-world dataset sizes.

---

## 14. Summary

### 14.1 Key takeaways

- SMOTE generates new synthetic minority class examples rather than exact duplicates.
- It reduces the overfitting risk associated with simple over-sampling.
- It requires properly scaled features for its distance-based calculations.

### 14.2 Important points to remember

- Scale features before applying SMOTE.
- Apply SMOTE strictly during training inside the cross validation folds.
- Use SMOTENC or SMOTEN for categorical data.
- Compare it against simple over-sampling class weights and ADASYN before choosing a final approach.

### 14.3 Quick revision

SMOTE creates genuinely new synthetic minority class examples by combining nearby real points reducing the overfitting risk of simple duplication. The next lesson covers ADASYN a refinement that focuses extra synthetic points on the hardest cases.

