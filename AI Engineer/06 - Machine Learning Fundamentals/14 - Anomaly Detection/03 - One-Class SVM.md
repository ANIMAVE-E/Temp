# One-Class SVM

*AI Engineer › Machine Learning Fundamentals › Anomaly Detection* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/one-class-svm

The previous lesson covered Isolation Forest which isolates points with random splits. This lesson covers One-Class SVM which instead learns a boundary around normal data.

![A boundary learned around the normal data region with points outside it treated as anomalies](../images/one-class-svm/1785842131573-719017451.png)

*This is exactly what one class SVM does: it learns a boundary around normal data and flags anything outside it.*

---

## 1. Introduction

### 1.1 What is it?

One-Class SVM learns a boundary that encloses the region where normal training data lives. New points inside the boundary are labelled normal (1) and points outside are labelled anomalies (−1). It was introduced by Schölkopf and colleagues in Neural Computation in 2001.

Under the hood it maps data into a high dimensional feature space with a kernel and finds the hyperplane that separates the data from the origin with the largest margin. With the RBF kernel this becomes a smooth closed boundary around the data in the original space. A closely related method called SVDD fits the smallest sphere around the data instead and gives the same result with the RBF kernel.

### 1.2 Why does it exist?

Often you have plenty of normal data and almost no labelled failures. A normal classifier needs both classes. One-Class SVM learns from the normal class only which is called novelty detection.

### 1.3 Why should you learn it?

One-Class SVM extends the Support Vector Machine from Module 11 to the case where only one class is known. It reuses the kernel trick and the support vector idea so it is a good way to deepen your understanding of SVMs as well.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A security guard at an IT park in Bengaluru learns the normal daily routine: staff badge in between 8 and 11 and the canteen gets busy at 1 and the parking empties by 9 at night. He has never seen a break in but he notices immediately when something falls outside that routine. One-Class SVM learns normal in the same way from normal examples only.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A factory has months of sensor readings from healthy motors and only a handful of recorded failures. One-Class SVM learns the healthy operating region from temperature and vibration and current and flags readings that fall outside it.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without a one class method a team with no failure examples could not train a supervised model at all. It would fall back to hand written thresholds per sensor.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Decision boundary | The learned surface separating the normal region from everything else |
| nu | A value between 0 and 1 that is an upper bound on the share of training points left outside and a lower bound on the share of support vectors |
| Kernel | A similarity function that lets the boundary curve. RBF is the usual choice |
| gamma | The RBF kernel width. Large gamma gives a tight wiggly boundary and small gamma gives a smooth wide one |
| Novelty detection | Training on clean normal data and flagging new points that look different |

### 3.2 Fundamental principles

One-Class SVM looks for the tightest boundary that still contains most of the training data. nu controls the trade off: it allows up to roughly a nu share of training points to fall outside so that a few odd training points do not stretch the boundary.

![Learning a tight boundary around normal data with points inside the boundary being normal and points outside being anomalies](../images/one-class-svm/1785749271219-260530404.png)

*This boundary-learning approach is exactly what separates One-Class SVM from the tree-based approach of Isolation Forest.*

### 3.3 Important components

- The decision boundary described by a small set of support vectors.
- nu which sets how many training points may fall outside.
- The kernel and gamma which set the shape and tightness of the boundary.
- decision_function which gives a signed distance: positive inside and negative outside.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Collect training data that you believe is normal.
> - Scale the features because the RBF kernel uses distances.
> - Choose nu from the share of noise you expect in the training data and choose gamma.
> - Fit the model and check how many training points fall outside.
> - Use predict or decision_function on new data to flag anomalies.

### 4.2 Internal processing

![Regular SVM separating two known classes and One-Class SVM separating normal from everything else both sharing the same kernel trick](../images/one-class-svm/1785749272658-35215565.png)

*This shared kernel trick is exactly the connection between the classification SVM covered in Module 11 and this anomaly detection variant.*

### 4.3 Data flow

Scaled normal data goes into the SVM solver which picks support vectors and an offset. New points are compared with those support vectors through the kernel and the result is a signed score whose sign gives the label.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers one global boundary. The next lesson covers Local Outlier Factor which compares each point with its own neighbourhood.

![This lesson covering one single global boundary with the next lesson covering comparing each point to its local neighborhood](../images/one-class-svm/1785749274128-908925490.png)

*One-Class SVM defines one boundary for the whole dataset. The next lesson introduces a more locally focused way of thinking about anomalies.*

### 5.2 Component interaction

- One-Class SVM extends the Support Vector Machine from Module 11 and uses the same kernels.
- It needs feature scaling like every distance or kernel based method in this course.
- Local Outlier Factor in the next lesson gives a local density based alternative.

### 5.3 Scalability considerations

Kernel SVM training grows roughly between the square and the cube of the number of rows so it becomes slow beyond a few tens of thousands of rows. For larger data scikit-learn offers SGDOneClassSVM which is linear and can be combined with a Nystroem kernel approximation.

### 5.4 Where it fits in production

Production systems use One-Class SVM when clean normal data is available and the data set is of moderate size such as sensor data from one machine type.

---

## 6. Examples

### 6.1 Beginner example

Train on 200 healthy motor readings and check five new readings.

```python
import numpy as np
import pandas as pd
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.svm import OneClassSVM

rng = np.random.default_rng(0)
normal = pd.DataFrame({
    "temperature": rng.normal(70, 2, 200),
    "vibration": rng.normal(0.5, 0.05, 200),
})

model = make_pipeline(StandardScaler(), OneClassSVM(kernel="rbf", nu=0.05, gamma="scale"))
model.fit(normal)

new_readings = pd.DataFrame({
    "temperature": [70.5, 68.9, 71.2, 85.0, 70.0],
    "vibration": [0.52, 0.47, 0.55, 0.51, 1.20],
})
new_readings["prediction"] = model.predict(new_readings)
print(new_readings.to_string(index=False))
```

Output:

```text
 temperature  vibration  prediction
        70.5       0.52           1
        68.9       0.47           1
        71.2       0.55           1
        85.0       0.51          -1
        70.0       1.20          -1
```

make_pipeline keeps the scaler and the model together so new data is scaled the same way and no feature name warning appears. The first three readings are healthy. The fourth is too hot and the fifth vibrates too much so both get −1.

### 6.2 Intermediate example

See how nu controls the share of training points left outside the boundary.

```python
import numpy as np
from sklearn.preprocessing import StandardScaler
from sklearn.svm import OneClassSVM

rng = np.random.default_rng(0)
X = StandardScaler().fit_transform(rng.normal(size=(500, 2)))

for nu in [0.05, 0.1, 0.2, 0.3]:
    model = OneClassSVM(kernel="rbf", nu=nu, gamma="scale").fit(X)
    outside = (model.predict(X) == -1).mean()
    support_share = len(model.support_) / len(X)
    print(f"nu={nu:<5} training points outside: {outside:.3f}  support vectors: {support_share:.3f}")
```

Output:

```text
nu=0.05  training points outside: 0.048  support vectors: 0.080
nu=0.1   training points outside: 0.100  support vectors: 0.120
nu=0.2   training points outside: 0.202  support vectors: 0.216
nu=0.3   training points outside: 0.296  support vectors: 0.308
```

The share of training points outside stays close to nu and the share of support vectors stays a little above it. That is exactly the double role nu plays. Pick nu from how much noise you think the training data contains. With very small nu values the solver tolerance can make the result drift so check the outside share after fitting.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Predictive maintenance teams train one class models on healthy machine data because failures are rare and every failure looks a bit different. A reading outside the healthy region triggers an inspection before the machine breaks down.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete example that trains on healthy machines and tests on held out healthy machines and on faulty ones.

```python
import numpy as np
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
from sklearn.svm import OneClassSVM

rng = np.random.default_rng(1)
train_normal = rng.normal([70, 0.5, 1200], [2, 0.05, 50], size=(800, 3))
test_normal = rng.normal([70, 0.5, 1200], [2, 0.05, 50], size=(200, 3))
test_faulty = rng.normal([78, 0.8, 1050], [3, 0.1, 80], size=(20, 3))

detector = make_pipeline(
    StandardScaler(),
    OneClassSVM(kernel="rbf", nu=0.02, gamma="scale"),
)
detector.fit(train_normal)

normal_pred = detector.predict(test_normal)
faulty_pred = detector.predict(test_faulty)
print("False alarms on healthy machines:", int((normal_pred == -1).sum()), "of 200")
print("Faults caught:", int((faulty_pred == -1).sum()), "of 20")

scores = detector.decision_function(test_faulty[:3])
print("Decision scores of first 3 faults:", scores.round(3))
```

Output:

```text
False alarms on healthy machines: 5 of 200
Faults caught: 20 of 20
Decision scores of first 3 faults: [-1.187 -1.182 -1.187]
```

### 7.2 Code explanation

- The pipeline scales and fits in one step and applies the same scaling at predict time.
- nu=0.02 allows about 2 percent of training points outside so about 2 percent of new healthy readings also end up outside. Here 5 of 200 are false alarms.
- All 20 faulty readings fall outside the boundary.
- The three faults get almost the same score near −1.19. Far from the training data the RBF kernel becomes zero so every distant point gets the same score. Use the sign for decisions but do not rank very distant points by this score.

### 7.3 Best coding practices

- Always scale inside a Pipeline so training and serving use the same scaling.
- Set nu from the expected share of noise in the training data and gamma by checking false alarms on held out normal data.
- If a few labelled anomalies exist use them only for validation and never for training.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn: OneClassSVM for kernel models and SGDOneClassSVM for large data.
- scikit-learn: StandardScaler and Pipeline for consistent preprocessing.
- scikit-learn: Nystroem kernel approximation to combine with SGDOneClassSVM.
- PyOD: wraps One-Class SVM alongside many other detectors.

### 8.2 Frameworks

scikit-learn Pipelines bundle scaling and OneClassSVM so the saved model file contains everything needed for scoring.

### 8.3 Tools

For two features plot decision_function on a grid with a contour at zero. Seeing the boundary makes it obvious when gamma is too large and the boundary hugs each training point.

### 8.4 When to use each

Use One-Class SVM when you have clean normal data of moderate size and want a smooth boundary. The next lesson covers Local Outlier Factor which judges each point against its neighbours.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Learns from normal data only.
- Can form curved boundaries through the kernel.
- Has a clear meaning for nu which makes the false alarm rate easy to reason about.

### 9.2 Drawbacks

- Slow on large data sets because of kernel computations.
- Sensitive to nu and gamma and to feature scaling.
- Anomalies hidden in the training data pull the boundary outward.
- Scores saturate far from the data so they are poor for ranking extreme points.

### 9.3 Trade-offs

One-Class SVM gives a smooth learned boundary from normal data only but trades away the speed of Isolation Forest and needs more careful tuning.

### 9.4 Common mistakes

- Forgetting to scale features.
- Picking a large gamma so the boundary wraps tightly around each training point and flags most new data.
- Training on data that already contains many anomalies.

---

## 10. Best Practices

### 10.1 Industry standards

Clean the training data first. Remove known incidents and maintenance periods so the model learns only healthy behaviour.

### 10.2 Optimization techniques

Tune nu and gamma together by measuring the false alarm rate on held out normal data and the catch rate on any labelled anomalies you have.

### 10.3 Performance recommendations

Above roughly 50,000 rows switch to SGDOneClassSVM with a Nystroem approximation or to Isolation Forest.

---

## 11. Real Company Usage

### 11.1 Research origin

Schölkopf and Platt and Shawe-Taylor and Smola and Williamson introduced the method in Estimating the Support of a High-Dimensional Distribution in Neural Computation in 2001. Tax and Duin described the closely related SVDD in 2004.

### 11.2 Industrial monitoring

One class models are widely used in research and industry for machine condition monitoring where healthy data is plentiful and failures are rare.

### 11.3 Open source tooling

scikit-learn provides OneClassSVM built on libsvm and the scalable SGDOneClassSVM. PyOD exposes the same model with a common detector interface.

### 11.4 Production architecture

A typical setup trains one model per machine type on a recent window of healthy data and scores readings every few minutes. Alerts go to a maintenance team and the model is retrained after any change to the machines.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Train a One-Class SVM on normal data from a public dataset and test it on held out normal and abnormal examples.

### 12.2 Step-by-step implementation

1. Gather a dataset of mostly normal examples and keep any labelled anomalies aside.
2. Split the normal data into training and test sets.
3. Build a Pipeline of StandardScaler and OneClassSVM.
4. Try a few nu and gamma values and record false alarms on held out normal data and catches on the anomalies.
5. Plot the boundary for two features to see the effect of gamma.

### 12.3 Production-ready approach

A production ready approach saves the whole pipeline with its nu and gamma and the date range of the training data and retrains when the definition of normal changes.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common bug is training on data that already contains anomalies. The boundary stretches to include them and similar anomalies later pass as normal.

### 13.2 Debugging techniques

If almost everything is flagged gamma is probably too large or the features were not scaled. If almost nothing is flagged check whether the training data was clean.

### 13.3 Monitoring

Monitor the share of flagged readings on known healthy periods. If it rises well above nu the normal behaviour has probably drifted and the model needs retraining.

### 13.4 Logging

Log the kernel and nu and gamma and the scaler statistics for each model version so any alert can be reproduced.

### 13.5 Security

If an attacker can feed data into the training window they can slowly widen the boundary. Train only on vetted data and keep the training window under access control.

### 13.6 Cost optimization

Kernel training cost grows quickly with rows. Subsample the normal data or use SGDOneClassSVM to keep training time and cost under control.

---

## 14. Summary

### 14.1 Key takeaways

- One-Class SVM learns a boundary around normal data and flags points outside it.
- nu bounds the share of training points outside and of support vectors.
- gamma controls how tight and curved the RBF boundary is.
- It needs scaled features and clean training data.

### 14.2 Important points to remember

- Scale inside a Pipeline.
- Check false alarms on held out normal data.
- Use SGDOneClassSVM or Isolation Forest for very large data.

### 14.3 Quick revision

One-Class SVM learns a boundary around normal data from normal examples only and flags anything outside it. The next lesson covers Local Outlier Factor which judges each point against its own neighbourhood.

