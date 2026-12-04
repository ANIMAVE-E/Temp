# Standardization

*AI Engineer › Machine Learning Fundamentals › Feature Scaling* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/classical-ml/standardization

The previous module ended with aggregation features and showed how to build useful new columns. This module covers the next step: putting those numeric features on comparable scales so that scale-sensitive algorithms can actually use them well.

![Raw values on different scales rescaled to mean zero and standard deviation one](../images/standardization/1785841570874-327124575.png)

*This is exactly what standardization does: it rescales a feature so it has a mean of zero and a standard deviation of one.*

---

## 1. Introduction

### 1.1 What is it?

Standardization rescales a numeric feature so it has a mean of zero and a standard deviation of one. Each value x becomes z = (x − μ) / σ where μ is the mean and σ is the standard deviation of that feature in the training data. The result is called a z-score. It tells you how many standard deviations a value sits above or below the average.

### 1.2 Why does it exist?

Features often come in very different units and sizes. Monthly income may run into lakhs of rupees while age stays between 18 and 90. Standardization removes the unit so every feature is measured in the same currency: standard deviations away from its own mean.

### 1.3 Why should you learn it?

Many popular algorithms are sensitive to scale. K-Nearest Neighbors and K-Means measure distances so the feature with the biggest numbers decides the distance. Ridge and Lasso penalise coefficient sizes and that penalty is only fair when features share a scale. Gradient descent also converges faster when features are on similar scales. Tree-based models such as decision trees and random forests split on thresholds and do not need scaling at all. Knowing both sides saves you from scaling blindly.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Riya scores 82 in a Physics test where the class average is 60 and the standard deviation is 11. Arjun scores 75 in a Maths test where the average is 70 and the standard deviation is 2.5. Raw marks make Riya look far ahead. Their z-scores tell the real story: Riya is (82 − 60) / 11 = 2 and Arjun is (75 − 70) / 2.5 = 2. Both are exactly two standard deviations above their class. Standardization gives you this fair comparison for any feature.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A lending app uses K-Nearest Neighbors to find past borrowers similar to a new applicant. Monthly income ranges from 30000 to 900000 rupees and age ranges from 18 to 90. A gap of just 1000 rupees in income outweighs a gap of 40 years in age. So the nearest borrowers are simply the ones with similar income and age is ignored. Standardizing both columns lets each feature count fairly in the distance.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without standardization a model may appear to favour a feature only because its numbers are large. That hides real signal in smaller features. It also makes regularized models shrink the wrong coefficients and slows down gradient-based training.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Standardization | Rescaling a feature to have a mean of zero and a standard deviation of one |
| Z-score | The standardized value of one data point: (x − μ) / σ |
| Mean (μ) | The average of the feature learned from the training data |
| Standard deviation (σ) | The typical spread around the mean. StandardScaler uses the population formula (ddof=0) |
| StandardScaler | The scikit-learn class that learns μ and σ in fit and applies them in transform |

### 3.2 Fundamental principles

Standardization subtracts the mean and divides by the standard deviation. This is a linear change so the shape of the distribution stays the same. A skewed feature is still skewed afterwards and an outlier is still an outlier. Standardization does not make data normally distributed. Changing the shape is the job of the log and power transforms later in this module.

![Income ranging from 30000 to 900000 and age ranging from 18 to 90 both going through standardization to become centered around zero](../images/standardization/1785741648759-558393375.png)

*This is exactly what standardization achieves putting very differently scaled features onto a common comparable footing.*

### 3.3 Important components

- The mean subtracted from every value. StandardScaler stores it in mean_.
- The standard deviation used to rescale the centered values. StandardScaler stores it in scale_.
- The fitted scaler itself which must be reused unchanged on validation data and test data and live data.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Split your data into training and test sets first as covered in the Train Validation Test Split lesson in Module 2.
> - Fit a StandardScaler on the training data only.
> - Transform both the training and test data using that same fitted scaler.
> - Train your model on the standardized training features and evaluate on the standardized test features.

### 4.2 Internal processing

![A feature with large raw values unfairly dominating distance-based models and a feature with small raw values being unfairly ignored](../images/standardization/1785741651402-131877955.png)

*This is precisely the problem standardization solves ensuring every feature gets a fair say based on its actual signal not its raw scale.*

### 4.3 Data flow

Take five incomes: 30000 45000 60000 75000 and 90000. The mean is 60000 and the population standard deviation is about 21213. So 90000 becomes (90000 − 60000) / 21213 ≈ 1.41. The value 60000 becomes 0 and 30000 becomes −1.41. A new value seen later is scaled with the same 60000 and 21213 and never with fresh statistics.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

This lesson covers centering data around the mean. The next lesson covers a related but different idea: scaling data into a fixed range.

![This lesson covering centering data around the mean with the next lesson covering scaling data into a fixed range](../images/standardization/1785741655283-632752664.png)

*Standardization and normalization are two of the most common scaling techniques each suited to slightly different situations.*

### 5.2 Component interaction

- Standardization must be fit only on training data following the Data Leakage lesson in Module 2.
- Distance-based algorithms such as K-Nearest Neighbors in Module 11 and K-Means in Module 12 rely heavily on standardized input.
- Regularized linear models such as Ridge and Lasso in Module 10 need it so the penalty treats every coefficient fairly.
- Gradient-based models including neural networks in the Deep Learning course train faster and more reliably with standardized input.

### 5.3 Scalability considerations

Standardization needs only the mean and variance of each column. For data that does not fit in memory StandardScaler offers partial_fit so you can learn those statistics batch by batch and then transform the full dataset.

### 5.4 Where it fits in production

Production systems save the fitted scaler from training and apply it identically to every new incoming record. The cleanest way is to save one Pipeline that holds both the scaler and the model.

---

## 6. Examples

### 6.1 Beginner example

Compute z-scores by hand for a small income column and confirm StandardScaler gives the same numbers.

```python
import numpy as np
from sklearn.preprocessing import StandardScaler

income = np.array([30000, 45000, 60000, 75000, 90000], dtype=float)

mean = income.mean()
std = income.std()
z_manual = (income - mean) / std

z_sklearn = StandardScaler().fit_transform(income.reshape(-1, 1)).ravel()

print("Mean:", mean, "Std:", round(std, 2))
print("Manual z-scores:", z_manual.round(3))
print("StandardScaler:", z_sklearn.round(3))
print("Sample std with ddof=1:", round(float(np.std(income, ddof=1)), 2))

# Output:
# Mean: 60000.0 Std: 21213.2
# Manual z-scores: [-1.414 -0.707  0.     0.707  1.414]
# StandardScaler: [-1.414 -0.707  0.     0.707  1.414]
# Sample std with ddof=1: 23717.08
```

The manual and library results match. Note the last line: pandas Series.std() and np.std(ddof=1) divide by n − 1 while StandardScaler divides by n. On small samples this gives slightly different numbers so do not mix the two when you check results by hand.

### 6.2 Intermediate example

Compare K-Nearest Neighbors with and without standardization on the Wine dataset that ships with scikit-learn. Its 13 columns range from fractions below one up to proline values in the hundreds and thousands.

```python
from sklearn.datasets import load_wine
from sklearn.model_selection import cross_val_score
from sklearn.neighbors import KNeighborsClassifier
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

X, y = load_wine(return_X_y=True)
print("Feature ranges from", X.min(axis=0).min().round(2), "to", X.max(axis=0).max().round(2))

raw_knn = KNeighborsClassifier(n_neighbors=5)
scaled_knn = make_pipeline(StandardScaler(), KNeighborsClassifier(n_neighbors=5))

print("KNN without scaling:", cross_val_score(raw_knn, X, y, cv=5).mean().round(3))
print("KNN with StandardScaler:", cross_val_score(scaled_knn, X, y, cv=5).mean().round(3))

# Output:
# Feature ranges from 0.13 to 1680.0
# KNN without scaling: 0.691
# KNN with StandardScaler: 0.949
```

Without scaling the proline column dominates every distance and accuracy is about 69 percent. Putting StandardScaler inside the Pipeline lifts it to about 95 percent. Because the scaler sits inside the Pipeline cross_val_score refits it on each training fold so no test fold leaks into the statistics.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> Credit scoring and fraud models built on regularized logistic regression standardize features like income and existing EMI amount and account age. The L2 penalty then treats every coefficient fairly. As a bonus each coefficient means the change in log-odds for a one standard deviation change in that feature which makes coefficients comparable across features.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is a complete working example that fits the scaler on training data only and inspects what it learned.

```python
import pandas as pd
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler

data = pd.DataFrame({
    "income": [30000, 55000, 62000, 48000, 71000, 39000, 84000, 45000, 52000, 66000],
    "age": [25, 34, 45, 23, 52, 40, 58, 29, 37, 48]
})

X_train, X_test = train_test_split(data, test_size=0.3, random_state=42)

scaler = StandardScaler()
X_train_scaled = scaler.fit_transform(X_train)
X_test_scaled = scaler.transform(X_test)

print("Learned means:", scaler.mean_.round(2).tolist())
print("Learned std devs:", scaler.scale_.round(2).tolist())
print("Train mean after scaling:", (X_train_scaled.mean(axis=0).round(2) + 0.0).tolist())
print("Train std after scaling:", X_train_scaled.std(axis=0).round(2).tolist())
print("Test mean after scaling:", X_test_scaled.mean(axis=0).round(2).tolist())

# Output:
# Learned means: [58000.0, 40.0]
# Learned std devs: [16809.86, 13.05]
# Train mean after scaling: [0.0, 0.0]
# Train std after scaling: [1.0, 1.0]
# Test mean after scaling: [-0.56, -0.23]
```

### 7.2 Code explanation

- fit_transform learns the mean and standard deviation of each column from the training rows and applies them in one step.
- mean_ and scale_ show exactly what was learned: an average income of 58000 and an average age of 40 for this split.
- transform on the test rows reuses those training numbers. That is why the test mean is not exactly zero and that is expected and correct.
- The training columns end with mean 0 and standard deviation 1 which confirms the scaler worked.

### 7.3 Best coding practices

- Always fit the scaler only on training data and never on the full dataset before splitting.
- Put the scaler inside a Pipeline or ColumnTransformer so cross-validation refits it on each fold automatically.
- Use StandardScaler(with_mean=False) for sparse matrices because subtracting the mean would make them dense.
- Save the fitted scaler or the whole Pipeline so it can be reused identically in production.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- scikit-learn StandardScaler the standard tool for standardization in Python.
- NumPy for computing z-scores by hand when checking results.
- pandas for inspecting each column's mean and spread before and after scaling.

### 8.2 Frameworks

scikit-learn Pipelines bundle standardization together with a model. ColumnTransformer lets you standardize only the numeric columns while other columns get different treatment.

### 8.3 Tools

In TensorFlow pipelines TensorFlow Transform offers tft.scale_to_z_score. It computes the mean and variance over the whole training set and stores them in the transform graph so serving uses exactly the same numbers.

### 8.4 When to use each

Use standardization for algorithms sensitive to feature scale like distance-based and gradient-based models. The next lesson covers Normalization scaling data into a fixed range.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Puts features on a common comparable scale.
- Often improves training speed and stability for gradient-based models.
- Makes coefficients of linear models comparable because each one is per standard deviation.

### 9.2 Drawbacks

- Standardized values are less directly interpretable than the original raw values.
- The mean and standard deviation are pulled by extreme outliers. The Robust Scaling lesson later in this module handles this.
- It does not fix skew. A long-tailed feature stays long-tailed after standardization.

### 9.3 Trade-offs

Standardization makes many algorithms perform better and train more reliably. But it trades away some of the intuitive interpretability of raw feature values.

### 9.4 Common mistakes

- Fitting the scaler on the full dataset before splitting into train and test.
- Forgetting to apply the same fitted scaler to new data in production.
- Expecting standardization to make a skewed feature look normal.

---

## 10. Best Practices

### 10.1 Industry standards

Always fit scaling on training data only and apply the same fitted transformation everywhere else.

### 10.2 Optimization techniques

Bundle standardization into a Pipeline alongside the model to keep behavior consistent automatically.

### 10.3 Performance recommendations

Standardize features before scale-sensitive algorithms such as K-Nearest Neighbors and SVMs. The same goes for regularized linear models and neural networks. Skip it for tree-based models such as random forests and gradient boosting since their splits do not depend on scale.

---

## 11. Real Company Usage

### 11.1 Google Machine Learning Crash Course

Google's free Machine Learning Crash Course teaches Z-score scaling as a core technique for numerical data alongside linear scaling and log scaling and clipping.

### 11.2 TensorFlow Transform

TensorFlow Transform in Google's TFX platform provides tft.scale_to_z_score. It is a real example of the fit once and reuse everywhere rule: statistics come from a full pass over training data and are frozen into the serving graph.

### 11.3 Batch Normalization

The 2015 Batch Normalization paper by Ioffe and Szegedy at Google applies the same idea inside neural networks. Each layer's activations are standardized per mini-batch and then given a learned scale and shift. You will meet it again in the Deep Learning Fundamentals course.

### 11.4 Layer Normalization in Transformers

GPT-style transformers including OpenAI's GPT-2 use layer normalization. It standardizes each token's activation vector to mean zero and unit variance before a learned scale and shift. The z-score idea from this lesson sits inside every modern large language model.

### 11.5 Amazon SageMaker Data Wrangler

Amazon SageMaker Data Wrangler offers a Scale values transform where standard scaling is one of the built-in options for preparing numeric columns.

### 11.6 Azure Automated ML

Microsoft's Azure Machine Learning automated ML tries scalers such as StandardScaler as part of the pipelines it searches over when it builds models on tabular data.

### 11.7 Production architecture

Production pipelines store the exact fitted scaler used during training and apply it consistently to every new prediction request.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Standardize a real dataset correctly fitting the scaler only on the training set.

### 12.2 Step-by-step implementation

1. Load a dataset with numeric features on very different scales.
2. Split the data into training and test sets.
3. Fit a StandardScaler only on the training set.
4. Apply the fitted scaler to both training and test sets.

### 12.3 Production-ready approach

A production-ready approach saves the whole Pipeline with joblib so the scaler and model can never get out of sync.

```python
import joblib
import numpy as np
from sklearn.datasets import load_wine
from sklearn.linear_model import LogisticRegression
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

X, y = load_wine(return_X_y=True)
pipeline = make_pipeline(StandardScaler(), LogisticRegression(max_iter=1000))
pipeline.fit(X, y)
joblib.dump(pipeline, "wine_pipeline.joblib")

loaded = joblib.load("wine_pipeline.joblib")
new_record = X[:1]
print("Prediction from saved pipeline:", loaded.predict(new_record))
print("Same scaler means:", np.allclose(loaded[0].mean_, pipeline[0].mean_))

# Output:
# Prediction from saved pipeline: [0]
# Same scaler means: True
```

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is accidentally fitting a new scaler on production data instead of reusing the one saved from training.

### 13.2 Debugging techniques

If predictions look wrong in production check that the exact same fitted scaler from training is being used.

### 13.3 Monitoring

Monitor the mean and standard deviation of incoming production data watching for drift away from the original training distribution.

### 13.4 Logging

Log the version of the fitted scaler used for every prediction making issues easier to trace.

### 13.5 Security

The saved scaler is part of the model. Load joblib or pickle files only from storage you trust because unpickling a file can run arbitrary code.

### 13.6 Cost optimization

Standardization is computationally cheap adding negligible cost to a production pipeline.

---

## 14. Summary

### 14.1 Key takeaways

- Standardization rescales a feature to have a mean of zero and standard deviation of one.
- It is essential for many distance-based and gradient-based algorithms.
- Always fit the scaler only on training data.

### 14.2 Important points to remember

- Save and reuse the fitted scaler consistently across training and production.
- Standardized values trade some interpretability for better model performance.
- Bundle scaling into a Pipeline to avoid accidental mistakes.

### 14.3 Quick revision

Standardization centers a feature around zero with a standard deviation of one helping many algorithms train faster and more reliably. The next lesson covers Normalization scaling data into a fixed range.

